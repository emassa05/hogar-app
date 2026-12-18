from datetime import date, datetime, timedelta
from typing import Any

import pytest
from httpx import AsyncClient

from app.common.clock import today_in
from tests.factories import (
    RegisteredUser,
    create_household,
    create_task,
    idempotency_headers,
    join_household,
)

TIMEZONE = "America/Santiago"


def today() -> date:
    return today_in(TIMEZONE)


def unplanned_url(household: dict[str, Any]) -> str:
    return f"/households/{household['id']}/unplanned-tasks"


def unplanned_payload(**overrides: object) -> dict[str, Any]:
    return {
        "title": "Destapar el lavaplatos",
        "category_key": "maintenance",
        "performed_on": today().isoformat(),
        "actual_duration_minutes": 40,
        "effort": 4,
        "mental_load": 2,
        "priority": "high",
        **overrides,
    }


@pytest.fixture
async def household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta, timezone=TIMEZONE)
    await join_household(client, pablo, marta, household["id"])
    return household


async def test_register_unplanned_task_as_completed_by_me(
    client: AsyncClient, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    performed_on = (today() - timedelta(days=2)).isoformat()

    response = await client.post(
        unplanned_url(household),
        json=unplanned_payload(performed_on=performed_on),
        headers=idempotency_headers(pablo),
    )

    assert response.status_code == 201, response.text
    body = response.json()
    assert body["origin"] == "unplanned"
    assert body["status"] == "completed"
    assert body["kind"] == "individual"
    assert body["performed_on"] == performed_on
    assert body["due_date"] == performed_on
    assert body["due_time"] is None
    assert body["estimated_duration_minutes"] == 40
    assert body["priority"] == "high"
    assert body["completed_at"] is not None
    assert body["created_by"]["user_id"] == pablo.user_id
    [participation] = body["participations"]
    assert participation["assignee"]["user_id"] == pablo.user_id
    assert participation["status"] == "completed"
    assert participation["actual_duration_minutes"] == 40
    events = await client.get(
        f"/households/{household['id']}/tasks/{body['id']}/events", headers=pablo.headers
    )
    created, completed = events.json()["items"]
    assert (created["type"], completed["type"]) == ("created", "completed")
    assert datetime.fromisoformat(created["occurred_at"]) < datetime.fromisoformat(
        completed["occurred_at"]
    )


@pytest.mark.parametrize("days_ago", [-1, 8])
async def test_dates_outside_the_last_week_are_rejected(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any], days_ago: int
) -> None:
    response = await client.post(
        unplanned_url(household),
        json=unplanned_payload(performed_on=(today() - timedelta(days=days_ago)).isoformat()),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 422
    error = response.json()["error"]
    assert error["code"] == "UNPLANNED_TASK_OUT_OF_RANGE"
    assert error["details"] == {
        "min_date": (today() - timedelta(days=7)).isoformat(),
        "max_date": today().isoformat(),
    }


async def test_oldest_allowed_day_is_accepted(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    response = await client.post(
        unplanned_url(household),
        json=unplanned_payload(performed_on=(today() - timedelta(days=7)).isoformat()),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 201


async def test_similar_tasks_ask_for_confirmation(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    existing = await create_task(
        client,
        marta,
        household["id"],
        title="Arreglar la llave",
        category_key="maintenance",
        activity_key=None,
        due_date=(today() + timedelta(days=1)).isoformat(),
        assignee_user_ids=[pablo.user_id],
    )
    await create_task(
        client,
        marta,
        household["id"],
        category_key="maintenance",
        activity_key=None,
        due_date=(today() + timedelta(days=2)).isoformat(),
    )

    rejected = await client.post(
        unplanned_url(household), json=unplanned_payload(), headers=idempotency_headers(marta)
    )

    assert rejected.status_code == 409
    error = rejected.json()["error"]
    assert error["code"] == "SIMILAR_TASKS_FOUND"
    [similar] = error["details"]["similar_tasks"]
    assert similar["task_id"] == existing["id"]
    assert similar["title"] == "Arreglar la llave"
    assert similar["date"] == existing["due_date"]
    assert [person["display_name"] for person in similar["assignees"]] == ["Pablo"]

    confirmed = await client.post(
        unplanned_url(household),
        json=unplanned_payload(confirm_despite_similar=True),
        headers=idempotency_headers(marta),
    )
    assert confirmed.status_code == 201


async def test_same_activity_in_another_category_is_not_similar(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    await create_task(client, marta, household["id"], due_date=today().isoformat())

    response = await client.post(
        unplanned_url(household), json=unplanned_payload(), headers=idempotency_headers(marta)
    )

    assert response.status_code == 201


async def test_same_activity_is_similar(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    await create_task(client, marta, household["id"], due_date=today().isoformat())

    response = await client.post(
        unplanned_url(household),
        json=unplanned_payload(category_key="cleaning", activity_key="bathroom_cleaning"),
        headers=idempotency_headers(marta),
    )

    assert response.json()["error"]["code"] == "SIMILAR_TASKS_FOUND"


async def test_register_is_idempotent(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    headers = idempotency_headers(marta)
    first = await client.post(unplanned_url(household), json=unplanned_payload(), headers=headers)
    second = await client.post(unplanned_url(household), json=unplanned_payload(), headers=headers)

    assert first.status_code == second.status_code == 201
    assert first.json() == second.json()


@pytest.mark.parametrize(
    "overrides",
    [
        {"category_key": "unknown"},
        {"activity_key": "cook"},
        {"actual_duration_minutes": 0},
        {"effort": 6},
        {"title": "   "},
    ],
)
async def test_invalid_unplanned_task_is_rejected(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    overrides: dict[str, Any],
) -> None:
    response = await client.post(
        unplanned_url(household),
        json=unplanned_payload(**overrides),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 422
