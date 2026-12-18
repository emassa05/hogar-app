from datetime import date, timedelta
from typing import Any

import pytest
from httpx import AsyncClient
from sqlalchemy import delete, update

from app.common.clock import today_in
from app.common.database import get_database
from app.modules.routines.models import Routine
from app.modules.tasks.models import Task
from tests.factories import (
    RegisteredUser,
    create_household,
    create_restriction,
    idempotency_headers,
    join_household,
)

TIMEZONE = "America/Santiago"


def today() -> date:
    return today_in(TIMEZONE)


def routines_url(household: dict[str, Any]) -> str:
    return f"/households/{household['id']}/routines"


def routine_payload(**overrides: object) -> dict[str, Any]:
    return {
        "title": "Sacar la basura",
        "category_key": "waste",
        "activity_key": "take_out_trash",
        "due_time": "21:00",
        "estimated_duration_minutes": 10,
        "effort": 2,
        "mental_load": 1,
        "recurrence": {"frequency": "daily"},
        "starts_on": today().isoformat(),
        "assignment": {"mode": "free"},
        **overrides,
    }


async def create_routine(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], **overrides: object
) -> dict[str, Any]:
    response = await client.post(
        routines_url(household),
        json=routine_payload(**overrides),
        headers=idempotency_headers(user),
    )
    assert response.status_code == 201, response.text
    return dict(response.json())


async def occurrences(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], routine_id: str
) -> list[dict[str, Any]]:
    response = await client.get(
        f"/households/{household['id']}/tasks",
        params={"routine_id": routine_id, "limit": 100},
        headers=user.headers,
    )
    assert response.status_code == 200, response.text
    return list(response.json()["items"])


def assignees(tasks: list[dict[str, Any]]) -> list[str | None]:
    return [
        task["participations"][0]["assignee"]["user_id"]
        if task["participations"][0]["assignee"]
        else None
        for task in tasks
    ]


@pytest.fixture
async def household(client: AsyncClient, marta: RegisteredUser) -> dict[str, Any]:
    return await create_household(client, marta, timezone=TIMEZONE)


@pytest.fixture
async def shared_household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta, timezone=TIMEZONE)
    await join_household(client, pablo, marta, household["id"])
    return household


async def test_create_weekly_routine_generates_four_weeks_of_occurrences(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    routine = await create_routine(
        client,
        marta,
        household,
        recurrence={"frequency": "weekly", "weekdays": [4, 0, 2]},
        assignment={"mode": "fixed", "member_ids": [marta.user_id]},
    )

    assert routine["recurrence"] == {
        "frequency": "weekly",
        "weekdays": [0, 2, 4],
        "day_of_month": None,
        "interval_days": None,
    }
    assert routine["recurrence_label"] == "Lunes, miércoles y viernes"
    assert routine["priority"] == "medium"
    assert routine["ends_on"] is None
    assert routine["version"] == 1
    assert [member["display_name"] for member in routine["members"]] == ["Marta"]
    assert routine["created_by"]["user_id"] == marta.user_id
    expected = [
        today() + timedelta(days=offset)
        for offset in range(28)
        if (today() + timedelta(days=offset)).weekday() in (0, 2, 4)
    ]
    assert routine["next_occurrence_on"] == expected[0].isoformat()
    tasks = await occurrences(client, marta, household, routine["id"])
    assert [task["due_date"] for task in tasks] == [day.isoformat() for day in expected]
    assert {task["origin"] for task in tasks} == {"routine"}
    assert {task["kind"] for task in tasks} == {"individual"}
    assert {task["due_time"] for task in tasks} == {"21:00"}
    assert set(assignees(tasks)) == {marta.user_id}
    fetched = await client.get(f"{routines_url(household)}/{routine['id']}", headers=marta.headers)
    assert fetched.json() == routine


async def test_rotation_alternates_members_in_order(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    routine = await create_routine(
        client,
        marta,
        shared_household,
        assignment={"mode": "rotating", "member_ids": [pablo.user_id, marta.user_id]},
    )

    tasks = await occurrences(client, marta, shared_household, routine["id"])

    assert len(tasks) == 28
    assert assignees(tasks)[:4] == [pablo.user_id, marta.user_id, pablo.user_id, marta.user_id]
    assert [member["display_name"] for member in routine["members"]] == ["Pablo", "Marta"]


async def test_rotation_skips_restricted_members(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    await create_restriction(
        client, pablo, shared_household["id"], target_type="category", key="waste"
    )

    routine = await create_routine(
        client,
        marta,
        shared_household,
        assignment={"mode": "rotating", "member_ids": [pablo.user_id, marta.user_id]},
    )

    assert set(assignees(await occurrences(client, marta, shared_household, routine["id"]))) == {
        marta.user_id
    }


async def test_rotation_skips_unavailable_members_and_frees_turn_without_candidates(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    profile_url = f"/households/{shared_household['id']}/members/me/availability"
    unavailable = today() + timedelta(days=1)
    pablo_saved = await client.put(
        profile_url,
        json={
            "slots": [{"weekday": day, "period": "evening"} for day in range(7)],
            "exceptions": [],
        },
        headers=pablo.headers,
    )
    marta_saved = await client.put(
        profile_url,
        json={
            "slots": [{"weekday": day, "period": "morning"} for day in range(7)],
            "exceptions": [{"date": unavailable.isoformat(), "period": None, "available": False}],
        },
        headers=marta.headers,
    )
    assert pablo_saved.status_code == marta_saved.status_code == 200, marta_saved.text

    evening = await create_routine(
        client,
        marta,
        shared_household,
        assignment={"mode": "rotating", "member_ids": [marta.user_id, pablo.user_id]},
    )
    morning = await create_routine(
        client,
        marta,
        shared_household,
        due_time="08:00",
        assignment={"mode": "rotating", "member_ids": [marta.user_id, pablo.user_id]},
    )

    assert set(assignees(await occurrences(client, marta, shared_household, evening["id"]))) == {
        pablo.user_id
    }
    morning_tasks = await occurrences(client, marta, shared_household, morning["id"])
    by_day = dict(
        zip([task["due_date"] for task in morning_tasks], assignees(morning_tasks), strict=True)
    )
    assert by_day[unavailable.isoformat()] is None
    assert by_day[today().isoformat()] == marta.user_id


async def test_monthly_routine_falls_back_to_last_day_of_month(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    routine = await create_routine(
        client,
        marta,
        household,
        recurrence={"frequency": "monthly", "day_of_month": 31},
        starts_on="2099-02-01",
    )

    assert routine["recurrence_label"] == "El día 31 de cada mes"
    assert routine["next_occurrence_on"] == "2099-02-28"
    assert await occurrences(client, marta, household, routine["id"]) == []


async def test_interval_routine_respects_end_date(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    routine = await create_routine(
        client,
        marta,
        household,
        recurrence={"frequency": "interval", "interval_days": 3},
        ends_on=(today() + timedelta(days=7)).isoformat(),
    )

    tasks = await occurrences(client, marta, household, routine["id"])

    assert routine["recurrence_label"] == "Cada 3 días"
    assert [task["due_date"] for task in tasks] == [
        (today() + timedelta(days=offset)).isoformat() for offset in (0, 3, 6)
    ]
    assert set(assignees(tasks)) == {None}


@pytest.mark.parametrize(
    "recurrence",
    [
        {"frequency": "weekly"},
        {"frequency": "weekly", "weekdays": []},
        {"frequency": "weekly", "weekdays": [1, 1]},
        {"frequency": "daily", "interval_days": 3},
        {"frequency": "interval", "interval_days": 1},
        {"frequency": "monthly", "day_of_month": 32},
    ],
)
async def test_invalid_recurrence_is_rejected(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    recurrence: dict[str, Any],
) -> None:
    response = await client.post(
        routines_url(household),
        json=routine_payload(recurrence=recurrence),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 422, response.text


@pytest.mark.parametrize(
    "assignment",
    [
        {"mode": "fixed", "member_ids": []},
        {"mode": "rotating", "member_ids": ["3f6c2a4e-8b1d-4c2a-9a57-1e2f3d4c5b6a"]},
        {"mode": "free", "member_ids": ["3f6c2a4e-8b1d-4c2a-9a57-1e2f3d4c5b6a"]},
    ],
)
async def test_invalid_assignment_is_rejected(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    assignment: dict[str, Any],
) -> None:
    response = await client.post(
        routines_url(household),
        json=routine_payload(assignment=assignment),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 422, response.text


async def test_end_before_start_is_rejected(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    response = await client.post(
        routines_url(household),
        json=routine_payload(starts_on="2099-05-02", ends_on="2099-05-01"),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 422


@pytest.mark.parametrize(
    "assignment_for",
    [
        lambda marta, pablo: {"mode": "rotating", "member_ids": [pablo, marta]},
        lambda marta, pablo: {"mode": "fixed", "member_ids": [marta]},
    ],
)
async def test_members_cannot_rotate_or_assign_others(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
    assignment_for: Any,
) -> None:
    response = await client.post(
        routines_url(shared_household),
        json=routine_payload(assignment=assignment_for(marta.user_id, pablo.user_id)),
        headers=idempotency_headers(pablo),
    )

    assert response.status_code == 403
    assert response.json()["error"]["code"] == "ADMIN_REQUIRED"


async def test_member_can_create_fixed_routine_for_self(
    client: AsyncClient,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    routine = await create_routine(
        client,
        pablo,
        shared_household,
        assignment={"mode": "fixed", "member_ids": [pablo.user_id]},
    )

    assert routine["assignment"] == {"mode": "fixed", "member_ids": [pablo.user_id]}


async def test_fixed_assignee_with_restriction_is_rejected(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    await create_restriction(
        client, pablo, shared_household["id"], target_type="activity", key="take_out_trash"
    )

    response = await client.post(
        routines_url(shared_household),
        json=routine_payload(assignment={"mode": "fixed", "member_ids": [pablo.user_id]}),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 409
    assert response.json()["error"]["code"] == "ASSIGNEE_RESTRICTED"


async def test_unknown_member_is_rejected(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    response = await client.post(
        routines_url(household),
        json=routine_payload(
            assignment={"mode": "fixed", "member_ids": ["3f6c2a4e-8b1d-4c2a-9a57-1e2f3d4c5b6a"]}
        ),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 404
    assert response.json()["error"]["code"] == "MEMBER_NOT_FOUND"


async def test_create_is_idempotent(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    headers = idempotency_headers(marta)
    first = await client.post(routines_url(household), json=routine_payload(), headers=headers)
    second = await client.post(routines_url(household), json=routine_payload(), headers=headers)

    assert first.json() == second.json()
    listed = await client.get(routines_url(household), headers=marta.headers)
    assert len(listed.json()["items"]) == 1


async def test_update_only_changes_pending_future_occurrences(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    routine = await create_routine(
        client,
        marta,
        household,
        assignment={"mode": "fixed", "member_ids": [marta.user_id]},
    )
    [first, *_] = await occurrences(client, marta, household, routine["id"])
    completion = await client.post(
        f"/households/{household['id']}/tasks/{first['id']}/participations/"
        f"{first['participations'][0]['id']}/completion",
        json={},
        headers=idempotency_headers(marta),
    )
    assert completion.status_code == 200, completion.text

    response = await client.put(
        f"{routines_url(household)}/{routine['id']}",
        json=routine_payload(
            title="Bajar la basura",
            due_time="22:30",
            version=routine["version"],
            assignment={"mode": "fixed", "member_ids": [marta.user_id]},
        ),
        headers=marta.headers,
    )

    assert response.status_code == 200, response.text
    assert response.json()["version"] == 2
    tasks = await occurrences(client, marta, household, routine["id"])
    assert len(tasks) == 28
    assert tasks[0]["id"] == first["id"]
    assert (tasks[0]["title"], tasks[0]["status"]) == ("Sacar la basura", "completed")
    assert {(task["title"], task["due_time"]) for task in tasks[1:]} == {
        ("Bajar la basura", "22:30")
    }


async def test_update_with_stale_version_conflicts(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    routine = await create_routine(client, marta, household)
    url = f"{routines_url(household)}/{routine['id']}"
    await client.put(url, json=routine_payload(version=1, title="Primera"), headers=marta.headers)

    response = await client.put(
        url, json=routine_payload(version=1, title="Segunda"), headers=marta.headers
    )

    assert response.status_code == 412
    assert response.json()["error"]["details"] == {"current_version": 2}


async def test_end_routine_removes_future_occurrences_and_hides_it_from_active(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    routine = await create_routine(client, marta, household)

    response = await client.delete(
        f"{routines_url(household)}/{routine['id']}", headers=marta.headers
    )

    assert response.status_code == 204
    assert await occurrences(client, marta, household, routine["id"]) == []
    active = await client.get(
        routines_url(household), params={"active": "true"}, headers=marta.headers
    )
    assert active.json()["items"] == []
    [ended] = (await client.get(routines_url(household), headers=marta.headers)).json()["items"]
    assert ended["next_occurrence_on"] is None


async def test_members_can_only_end_their_own_routines(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    routine = await create_routine(client, marta, shared_household)
    own = await create_routine(client, pablo, shared_household)

    forbidden = await client.delete(
        f"{routines_url(shared_household)}/{routine['id']}", headers=pablo.headers
    )
    allowed = await client.delete(
        f"{routines_url(shared_household)}/{own['id']}", headers=pablo.headers
    )

    assert forbidden.status_code == 403
    assert allowed.status_code == 204


async def test_listing_tasks_extends_the_generation_horizon(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    routine = await create_routine(client, marta, household)
    cutoff = today() + timedelta(days=13)
    async with get_database().session_factory() as session:
        await session.execute(
            delete(Task).where(Task.routine_id == routine["id"], Task.due_date > cutoff)
        )
        await session.execute(
            update(Routine).where(Routine.id == routine["id"]).values(generated_until=cutoff)
        )
        await session.commit()
    assert len(await occurrences(client, marta, household, routine["id"])) == 28

    async with get_database().session_factory() as session:
        await session.execute(
            update(Routine).where(Routine.id == routine["id"]).values(generated_until=today())
        )
        await session.commit()

    tasks = await occurrences(client, marta, household, routine["id"])

    assert len(tasks) == 28
    assert len({task["due_date"] for task in tasks}) == 28


async def test_routines_are_paginated(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    for title in ("Uno", "Dos", "Tres"):
        await create_routine(client, marta, household, title=title)

    first = await client.get(routines_url(household), params={"limit": 2}, headers=marta.headers)
    second = await client.get(
        routines_url(household),
        params={"limit": 2, "cursor": first.json()["next_cursor"]},
        headers=marta.headers,
    )

    assert [item["title"] for item in first.json()["items"]] == ["Uno", "Dos"]
    assert [item["title"] for item in second.json()["items"]] == ["Tres"]
    assert second.json()["next_cursor"] is None


async def test_unknown_routine_is_not_found(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    response = await client.get(
        f"{routines_url(household)}/3f6c2a4e-8b1d-4c2a-9a57-1e2f3d4c5b6a", headers=marta.headers
    )

    assert response.status_code == 404
    assert response.json()["error"]["code"] == "ROUTINE_NOT_FOUND"
