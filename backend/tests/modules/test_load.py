from datetime import UTC, date, datetime, timedelta
from typing import Any

import pytest
from httpx import AsyncClient

from app.common.clock import today_in
from tests.factories import (
    RegisteredUser,
    add_capacity,
    complete_participation_at,
    create_household,
    create_task,
    idempotency_headers,
    join_household,
    register_user,
    set_threshold,
    update_membership,
    update_task,
)

TIMEZONE = "America/Santiago"
MONDAY = date(2026, 9, 7)
SUNDAY = date(2026, 9, 13)
LONG_AGO = datetime(2026, 1, 1, tzinfo=UTC)
EMPTY_FIGURES = {
    "task_count": 0,
    "occurrence_count": 0,
    "duration_minutes": 0,
    "effort_points": 0,
    "mental_load_points": 0,
    "load_index": 0,
}


async def get_load(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    day: date = MONDAY,
    period: str = "week",
) -> dict[str, Any]:
    response = await client.get(
        f"/households/{household['id']}/load",
        params={"period": period, "date": day.isoformat()},
        headers=user.headers,
    )
    assert response.status_code == 200, response.text
    return dict(response.json())


async def get_breakdown(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    kind: str,
    member: str = "me",
    day: date = MONDAY,
) -> dict[str, Any]:
    response = await client.get(
        f"/households/{household['id']}/load/members/{member}",
        params={"period": "week", "date": day.isoformat(), "kind": kind},
        headers=user.headers,
    )
    assert response.status_code == 200, response.text
    return dict(response.json())


def member_load(load: dict[str, Any], user: RegisteredUser) -> dict[str, Any]:
    [found] = [m for m in load["members"] if m["member"]["user_id"] == user.user_id]
    return dict(found)


@pytest.fixture
async def household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta, timezone=TIMEZONE)
    joined = await join_household(client, pablo, marta, household["id"])
    for user in (marta, pablo):
        await update_membership(household, user, joined_at=LONG_AGO)
    return {**household, "version": joined["version"]}


async def test_empty_period_has_null_shares_and_not_configured_capacity(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    load = await get_load(client, marta, household, date(2026, 9, 9))

    assert load["period"] == {
        "granularity": "week",
        "range": {"start": "2026-09-07", "end": "2026-09-13"},
    }
    assert load["previous_period"]["range"] == {"start": "2026-08-31", "end": "2026-09-06"}
    assert load["formula_version"] == "1"
    assert load["capacity_status"] == "not_configured"
    assert load["imbalance_threshold_percent"] is None
    assert load["totals"] == {"planned": EMPTY_FIGURES, "completed": EMPTY_FIGURES}
    assert {member["member"]["display_name"] for member in load["members"]} == {"Marta", "Pablo"}
    for member in load["members"]:
        assert member["capacity_percent"] is None
        assert member["planned_share_percent"] is None
        assert member["completed_share_percent"] is None
        assert member["deviation_points"] is None
        assert member["is_imbalanced"] is None


async def test_approved_formula_shares_and_imbalance(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    await create_task(
        client,
        marta,
        household["id"],
        due_date="2026-09-08",
        estimated_duration_minutes=60,
        effort=4,
        mental_load=2,
        priority="low",
        assignee_user_ids=[marta.user_id],
    )
    await create_task(
        client,
        marta,
        household["id"],
        due_date="2026-09-09",
        estimated_duration_minutes=20,
        effort=2,
        mental_load=4,
        priority="high",
        assignee_user_ids=[pablo.user_id],
    )
    await add_capacity(household, MONDAY, (marta, 70), (pablo, 30))
    await set_threshold(client, marta, household, 5)

    load = await get_load(client, marta, household)

    mine, theirs = member_load(load, marta), member_load(load, pablo)
    assert mine["planned"]["load_index"] == 180
    assert theirs["planned"]["load_index"] == 60
    assert load["totals"]["planned"]["load_index"] == 240
    assert (mine["planned_share_percent"], theirs["planned_share_percent"]) == (75, 25)
    assert (mine["capacity_percent"], theirs["capacity_percent"]) == (70, 30)
    assert (mine["deviation_points"], theirs["deviation_points"]) == (5, -5)
    assert mine["is_imbalanced"] is theirs["is_imbalanced"] is False
    assert load["capacity_status"] == "configured"

    await set_threshold(client, marta, {**household, "version": household["version"] + 1}, 4)
    stricter = await get_load(client, marta, household)
    assert [member["is_imbalanced"] for member in stricter["members"]] == [True, True]


async def test_shared_task_is_split_once_and_free_parts_are_not_counted(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    await create_task(
        client,
        marta,
        household["id"],
        kind="shared",
        participant_count=3,
        due_date="2026-09-08",
        estimated_duration_minutes=90,
        effort=3,
        mental_load=3,
        assignee_user_ids=[marta.user_id, pablo.user_id],
    )

    load = await get_load(client, marta, household)

    assert member_load(load, marta)["planned"] == {
        "task_count": 1,
        "occurrence_count": 1,
        "duration_minutes": 30,
        "effort_points": 1,
        "mental_load_points": 1,
        "load_index": 90,
    }
    assert load["totals"]["planned"] == {
        "task_count": 1,
        "occurrence_count": 1,
        "duration_minutes": 60,
        "effort_points": 2,
        "mental_load_points": 2,
        "load_index": 180,
    }


async def test_shared_completions_use_mean_duration_and_each_persons_own_day(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(
        client,
        marta,
        household["id"],
        kind="shared",
        due_date="2026-09-13",
        estimated_duration_minutes=10,
        effort=2,
        mental_load=2,
        assignee_user_ids=[marta.user_id, pablo.user_id],
    )
    await complete_participation_at(
        task, datetime(2026, 9, 14, 1, tzinfo=UTC), 0, 40, finishes_task=False
    )
    await complete_participation_at(task, datetime(2026, 9, 14, 4, tzinfo=UTC), 1, 60)

    week = await get_load(client, marta, household)
    following = await get_load(client, marta, household, SUNDAY + timedelta(days=1))

    assert member_load(week, marta)["completed"]["duration_minutes"] == 25
    assert member_load(week, marta)["completed"]["load_index"] == 50
    assert member_load(week, pablo)["completed"] == EMPTY_FIGURES
    assert member_load(following, pablo)["completed"]["duration_minutes"] == 25
    assert member_load(following, marta)["previous_completed"]["duration_minutes"] == 25


async def test_task_due_on_sunday_and_completed_on_monday_belongs_to_both_weeks(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(
        client, marta, household["id"], due_date="2026-09-13", assignee_user_ids=[marta.user_id]
    )
    await complete_participation_at(task, datetime(2026, 9, 14, 12, tzinfo=UTC))

    due_week = member_load(await get_load(client, marta, household), marta)
    done_week = member_load(await get_load(client, marta, household, date(2026, 9, 14)), marta)

    assert due_week["planned"]["occurrence_count"] == 1
    assert due_week["completed"]["occurrence_count"] == 0
    assert done_week["planned"]["occurrence_count"] == 0
    assert done_week["completed"]["occurrence_count"] == 1
    assert done_week["completed"]["duration_minutes"] == 30


async def test_unplanned_task_counts_only_as_completed_on_the_day_it_was_done(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    performed_on = today_in(TIMEZONE) - timedelta(days=7)
    response = await client.post(
        f"/households/{household['id']}/unplanned-tasks",
        json={
            "title": "Destapar el lavaplatos",
            "category_key": "maintenance",
            "performed_on": performed_on.isoformat(),
            "actual_duration_minutes": 40,
            "effort": 4,
            "mental_load": 2,
        },
        headers=idempotency_headers(marta),
    )
    assert response.status_code == 201, response.text

    performed_week = member_load(await get_load(client, marta, household, performed_on), marta)
    current_week = member_load(await get_load(client, marta, household, today_in(TIMEZONE)), marta)

    assert performed_week["planned"] == EMPTY_FIGURES
    assert performed_week["completed"]["load_index"] == 120
    assert current_week["completed"] == EMPTY_FIGURES


async def test_month_range_and_previous_month(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    for due_date in ("2026-01-31", "2026-02-01", "2026-02-28", "2026-03-01"):
        await create_task(
            client, marta, household["id"], due_date=due_date, assignee_user_ids=[marta.user_id]
        )

    load = await get_load(client, marta, household, date(2026, 2, 10), "month")

    assert load["period"]["range"] == {"start": "2026-02-01", "end": "2026-02-28"}
    assert load["previous_period"]["range"] == {"start": "2026-01-01", "end": "2026-01-31"}
    assert member_load(load, marta)["planned"]["occurrence_count"] == 2
    assert member_load(load, marta)["previous_planned"]["occurrence_count"] == 1


async def test_routine_occurrences_count_as_one_task_and_are_generated_on_read(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    next_week = today_in(TIMEZONE) + timedelta(days=7)
    created = await client.post(
        f"/households/{household['id']}/routines",
        json={
            "title": "Sacar la basura",
            "category_key": "waste",
            "estimated_duration_minutes": 10,
            "effort": 2,
            "mental_load": 2,
            "recurrence": {"frequency": "daily"},
            "assignment": {"mode": "fixed", "member_ids": [marta.user_id]},
        },
        headers=idempotency_headers(marta),
    )
    assert created.status_code == 201, created.text

    load = await get_load(client, marta, household, next_week)

    planned = member_load(load, marta)["planned"]
    assert (planned["task_count"], planned["occurrence_count"]) == (1, 7)
    assert planned["duration_minutes"] == 70


async def test_deleting_a_task_keeps_what_already_happened(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    done = await create_task(
        client, marta, household["id"], due_date="2026-09-08", assignee_user_ids=[marta.user_id]
    )
    await complete_participation_at(done, datetime(2026, 9, 8, 15, tzinfo=UTC))
    withdrawn = await create_task(
        client, marta, household["id"], due_date="2026-09-10", assignee_user_ids=[marta.user_id]
    )
    expired = await create_task(
        client, marta, household["id"], due_date="2026-09-09", assignee_user_ids=[marta.user_id]
    )
    await update_task(done, deleted_at=datetime(2026, 9, 9, 12, tzinfo=UTC))
    await update_task(withdrawn, deleted_at=datetime(2026, 9, 10, 12, tzinfo=UTC))
    await update_task(expired, deleted_at=datetime(2026, 9, 10, 12, tzinfo=UTC))

    mine = member_load(await get_load(client, marta, household), marta)

    assert mine["planned"]["occurrence_count"] == 2
    assert mine["completed"]["occurrence_count"] == 1


async def test_former_member_with_load_is_listed_without_capacity(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    await create_task(
        client, marta, household["id"], due_date="2026-09-08", assignee_user_ids=[pablo.user_id]
    )
    await client.post(f"/households/{household['id']}/leave", headers=pablo.headers)

    load = await get_load(client, marta, household)
    other_week = await get_load(client, marta, household, date(2026, 10, 5))
    detail = await get_breakdown(client, marta, household, "planned", pablo.user_id)

    former = member_load(load, pablo)
    assert former["member"]["is_active"] is False
    assert former["planned_share_percent"] == 100
    assert detail["member"]["is_active"] is False
    assert len(detail["items"]) == 1
    assert [m["member"]["user_id"] for m in other_week["members"]] == [marta.user_id]


async def test_capacity_in_force_then_is_used_after_the_composition_changes(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    await add_capacity(household, date(2026, 8, 31), (marta, 60), (pablo, 40))
    await add_capacity(household, date(2026, 9, 14), (marta, 20), (pablo, 80))
    await client.post(f"/households/{household['id']}/leave", headers=pablo.headers)
    await join_household(client, pablo, marta, household["id"])

    async def capacities(day: date) -> list[int | str | None]:
        load = await get_load(client, marta, household, day)
        return [
            member_load(load, marta)["capacity_percent"],
            load["capacity_status"],
        ]

    assert await capacities(date(2026, 8, 24)) == [None, "not_configured"]
    assert await capacities(MONDAY) == [60, "configured"]
    assert await capacities(date(2026, 9, 14)) == [20, "configured"]
    assert await capacities(today_in(TIMEZONE)) == [None, "not_configured"]


async def test_capacity_starting_next_monday_applies_to_next_week_only(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    today = today_in(TIMEZONE)
    next_monday = today + timedelta(days=7 - today.weekday())
    await add_capacity(household, next_monday, (marta, 60), (pablo, 40))

    current = await get_load(client, marta, household, today)
    following = await get_load(client, marta, household, next_monday)

    assert current["capacity_status"] == "not_configured"
    assert member_load(following, marta)["capacity_percent"] == 60


async def test_member_breakdown_lists_each_task_unweighted(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    shared = await create_task(
        client,
        marta,
        household["id"],
        title="Ordenar",
        kind="shared",
        due_date="2026-09-09",
        estimated_duration_minutes=40,
        assignee_user_ids=[marta.user_id, pablo.user_id],
    )
    await create_task(
        client,
        marta,
        household["id"],
        title="Barrer",
        due_date="2026-09-08",
        assignee_user_ids=[marta.user_id],
    )
    await complete_participation_at(
        shared, datetime(2026, 9, 10, 2, tzinfo=UTC), 0, 55, finishes_task=False
    )

    planned = await get_breakdown(client, marta, household, "planned")
    completed = await get_breakdown(client, pablo, household, "completed", marta.user_id)

    assert planned["range"] == {"start": "2026-09-07", "end": "2026-09-13"}
    assert planned["kind"] == "planned"
    assert [item["title"] for item in planned["items"]] == ["Barrer", "Ordenar"]
    assert planned["items"][1]["duration_minutes"] == 40
    assert completed["items"] == [
        {
            "task_id": shared["id"],
            "title": "Ordenar",
            "category_name": "Limpieza",
            "date": "2026-09-09",
            "duration_minutes": 55,
            "effort": 3,
            "mental_load": 2,
            "load_share": 0.5,
            "priority": "medium",
        }
    ]


async def test_load_requires_membership(
    client: AsyncClient, sms: Any, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    outsider = await register_user(client, sms, phone="+56987652222", name="Olga")
    for path in ("load", "load/members/me"):
        response = await client.get(
            f"/households/{household['id']}/{path}",
            params={"period": "week", "kind": "planned"},
            headers=outsider.headers,
        )
        assert response.status_code == 404
        assert response.json()["error"]["code"] == "HOUSEHOLD_NOT_FOUND"
    stranger = await client.get(
        f"/households/{household['id']}/load/members/{outsider.user_id}",
        params={"period": "week", "kind": "planned"},
        headers=marta.headers,
    )
    assert stranger.status_code == 404
    assert stranger.json()["error"]["code"] == "MEMBER_NOT_FOUND"


@pytest.mark.parametrize(
    ("path", "params"),
    [
        ("load", {}),
        ("load", {"period": "custom"}),
        ("load", {"period": "week", "date": "0001-01-01"}),
        ("load", {"period": "week", "date": "ayer"}),
        ("load/members/me", {"period": "week"}),
        ("load/members/nadie", {"period": "week", "kind": "planned"}),
    ],
)
async def test_load_rejects_invalid_queries(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    path: str,
    params: dict[str, str],
) -> None:
    response = await client.get(
        f"/households/{household['id']}/{path}", params=params, headers=marta.headers
    )
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"
