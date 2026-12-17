import uuid
from datetime import UTC, date, datetime, timedelta
from typing import Any

import pytest
from httpx import AsyncClient
from sqlalchemy import update

from app.modules.tasks.models import TaskEvent, TaskEventType
from tests.factories import (
    RegisteredUser,
    add_capacity,
    complete_participation_at,
    create_household,
    create_task,
    execute_statements,
    idempotency_headers,
    join_household,
    register_user,
    update_membership,
    update_task,
)

TIMEZONE = "America/Santiago"
LONG_AGO = datetime(2025, 1, 1, tzinfo=UTC)
COUNTS = ("completed_count", "overdue_count", "reassigned_count", "unplanned_count")


async def get_statistics(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], **params: str
) -> dict[str, Any]:
    response = await client.get(
        f"/households/{household['id']}/statistics", params=params, headers=user.headers
    )
    assert response.status_code == 200, response.text
    return dict(response.json())


async def september_week(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any]
) -> dict[str, Any]:
    return await get_statistics(client, user, household, period="week", date="2026-09-09")


async def get_history(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], **params: str
) -> dict[str, Any]:
    response = await client.get(
        f"/households/{household['id']}/history", params=params, headers=user.headers
    )
    assert response.status_code == 200, response.text
    return dict(response.json())


def statistics_of(statistics: dict[str, Any], user: RegisteredUser) -> dict[str, Any]:
    [found] = [m for m in statistics["members"] if m["member"]["user_id"] == user.user_id]
    return dict(found)


def counts(statistics: dict[str, Any]) -> tuple[int, ...]:
    return tuple(statistics[name] for name in COUNTS)


async def date_events(task: dict[str, Any], occurred_at: datetime, *types: TaskEventType) -> None:
    await execute_statements(
        update(TaskEvent)
        .where(TaskEvent.task_id == uuid.UUID(task["id"]), TaskEvent.type.in_(types))
        .values(occurred_at=occurred_at)
    )


async def post_swap(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], path: str, **json: object
) -> dict[str, Any]:
    response = await client.post(
        f"/households/{household['id']}/swap-requests{path}",
        json=json,
        headers=idempotency_headers(user),
    )
    assert response.status_code in (200, 201), response.text
    return dict(response.json())


@pytest.fixture
async def household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta, timezone=TIMEZONE)
    await join_household(client, pablo, marta, household["id"])
    for user in (marta, pablo):
        await update_membership(household, user, joined_at=LONG_AGO)
    return household


async def test_empty_week(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    statistics = await september_week(client, marta, household)

    week = {"start": "2026-09-07", "end": "2026-09-13"}
    assert statistics["range"] == week
    assert counts(statistics["totals"]) == (0, 0, 0, 0)
    assert statistics["totals"]["planned"]["load_index"] == 0
    assert [point["range"] for point in statistics["series"]] == [week]
    assert len(statistics["series"][0]["members"]) == len(statistics["members"]) == 2
    assert statistics_of(statistics, marta)["capacity_percent"] is None


async def test_counts_completed_late_and_expired_participations(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    both = [marta.user_id, pablo.user_id]
    shared = await create_task(
        client, marta, household["id"], kind="shared", due_date="2026-09-08", assignee_user_ids=both
    )
    await complete_participation_at(
        shared, datetime(2026, 9, 8, 22, tzinfo=UTC), 0, finishes_task=False
    )
    late = await create_task(
        client, marta, household["id"], due_date="2026-09-09", assignee_user_ids=[marta.user_id]
    )
    await complete_participation_at(late, datetime(2026, 9, 10, 12, tzinfo=UTC))
    await create_task(client, marta, household["id"], due_date="2026-09-09")

    statistics = await september_week(client, marta, household)

    assert counts(statistics_of(statistics, marta)) == (2, 1, 0, 0)
    assert counts(statistics_of(statistics, pablo)) == (0, 1, 0, 0)
    assert counts(statistics["totals"]) == (2, 2, 0, 0)
    assert statistics["totals"]["planned"]["occurrence_count"] == 2


async def test_future_tasks_are_planned_but_not_overdue(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    await create_task(
        client, marta, household["id"], due_date="2099-10-06", assignee_user_ids=[marta.user_id]
    )

    statistics = await get_statistics(client, marta, household, period="week", date="2099-10-06")

    assert counts(statistics["totals"]) == (0, 0, 0, 0)
    assert statistics["totals"]["planned"]["occurrence_count"] == 1


async def test_unplanned_tasks_are_completed_and_never_overdue(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(
        client, marta, household["id"], due_date="2026-09-08", assignee_user_ids=[marta.user_id]
    )
    await update_task(task, origin="unplanned", performed_on=date(2026, 9, 8), due_time=None)
    await complete_participation_at(task, datetime(2026, 9, 15, 12, tzinfo=UTC), 0, 45)

    statistics = await september_week(client, marta, household)

    assert counts(statistics_of(statistics, marta)) == (1, 0, 0, 1)
    assert statistics["totals"]["completed"]["duration_minutes"] == 45
    assert statistics["totals"]["planned"]["occurrence_count"] == 0


async def test_reassignments_count_for_whoever_receives_the_task(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    tasks = [
        await create_task(
            client, marta, household["id"], title=title, assignee_user_ids=[owner.user_id]
        )
        for title, owner in (("Asignada", marta), ("Ofrecida", marta), ("Pedida", pablo))
    ]
    free = await create_task(client, marta, household["id"], title="Libre")
    for task in (tasks[0], free):
        participation_id = task["participations"][0]["id"]
        await client.put(
            f"/households/{household['id']}/tasks/{task['id']}"
            f"/participations/{participation_id}/assignee",
            json={"user_id": pablo.user_id},
            headers=marta.headers,
        )
    swap = await post_swap(
        client,
        marta,
        household,
        "",
        type="swap",
        offered_participation_id=tasks[1]["participations"][0]["id"],
        requested_participation_id=tasks[2]["participations"][0]["id"],
    )
    await post_swap(client, pablo, household, f"/{swap['id']}/accept")
    moment = datetime(2026, 9, 14, 2, tzinfo=UTC)
    for task in (*tasks, free):
        await date_events(task, moment, TaskEventType.ASSIGNED, TaskEventType.SWAPPED)

    statistics = await september_week(client, marta, household)

    assert statistics_of(statistics, pablo)["reassigned_count"] == 2
    assert statistics_of(statistics, marta)["reassigned_count"] == 1
    assert statistics["totals"]["reassigned_count"] == 3


async def test_former_members_and_deleted_tasks_are_kept(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    await add_capacity(household, date(2026, 9, 7), (marta, 40), (pablo, 60))
    done = await create_task(
        client, marta, household["id"], due_date="2026-09-08", assignee_user_ids=[pablo.user_id]
    )
    await complete_participation_at(done, datetime(2026, 9, 8, 15, tzinfo=UTC))
    expired = await create_task(
        client, marta, household["id"], due_date="2026-09-09", assignee_user_ids=[pablo.user_id]
    )
    for task in (done, expired):
        deleted = await client.delete(
            f"/households/{household['id']}/tasks/{task['id']}", headers=marta.headers
        )
        assert deleted.status_code == 204
    await client.post(f"/households/{household['id']}/leave", headers=pablo.headers)

    former = statistics_of(await september_week(client, marta, household), pablo)

    assert former["member"]["is_active"] is False
    assert counts(former) == (1, 1, 0, 0)
    assert former["capacity_percent"] == 60


async def test_capacity_is_the_one_in_force_when_each_point_starts(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    await add_capacity(household, date(2026, 9, 7), (marta, 40), (pablo, 60))
    await add_capacity(household, date(2026, 9, 14), (marta, 50), (pablo, 50))

    statistics = await get_statistics(
        client, marta, household, period="custom", **{"from": "2026-08-31", "to": "2026-09-20"}
    )

    assert statistics_of(statistics, marta)["capacity_percent"] is None
    assert [statistics_of(point, marta)["capacity_percent"] for point in statistics["series"]] == [
        None,
        40,
        50,
    ]


async def test_custom_series_switches_from_weeks_to_months_after_92_days(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    for due_date in ("2026-01-07", "2026-04-08"):
        await create_task(
            client, marta, household["id"], due_date=due_date, assignee_user_ids=[marta.user_id]
        )
    start = date(2026, 1, 7)

    async def series(days: int) -> list[dict[str, Any]]:
        end = start + timedelta(days=days - 1)
        statistics = await get_statistics(
            client,
            marta,
            household,
            period="custom",
            **{"from": start.isoformat(), "to": end.isoformat()},
        )
        return list(statistics["series"])

    weekly, monthly, longest = await series(92), await series(93), await series(366)

    assert weekly[0]["range"] == {"start": "2026-01-07", "end": "2026-01-11"}
    assert weekly[1]["range"] == {"start": "2026-01-12", "end": "2026-01-18"}
    assert weekly[-1]["range"] == {"start": "2026-04-06", "end": "2026-04-08"}
    assert [
        statistics_of(point, marta)["planned"]["occurrence_count"]
        for point in (weekly[0], weekly[1], weekly[-1])
    ] == [1, 0, 1]
    assert [point["range"] for point in monthly] == [
        {"start": "2026-01-07", "end": "2026-01-31"},
        {"start": "2026-02-01", "end": "2026-02-28"},
        {"start": "2026-03-01", "end": "2026-03-31"},
        {"start": "2026-04-01", "end": "2026-04-09"},
    ]
    assert len(longest) == 13


async def test_month_has_a_single_point(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    statistics = await get_statistics(client, marta, household, period="month", date="2026-02-10")

    assert statistics["range"] == {"start": "2026-02-01", "end": "2026-02-28"}
    assert [point["range"] for point in statistics["series"]] == [statistics["range"]]


@pytest.mark.parametrize(
    "params",
    [
        {},
        {"period": "year"},
        {"period": "custom"},
        {"period": "custom", "from": "2026-01-01"},
        {"period": "custom", "from": "2026-02-01", "to": "2026-01-31"},
        {"period": "custom", "from": "2026-01-01", "to": "2027-01-02"},
    ],
)
async def test_statistics_reject_invalid_ranges(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any], params: dict[str, str]
) -> None:
    response = await client.get(
        f"/households/{household['id']}/statistics", params=params, headers=marta.headers
    )
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


async def test_history_lists_events_of_deleted_tasks_newest_first(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"], title="Barrer")
    await client.delete(f"/households/{household['id']}/tasks/{task['id']}", headers=marta.headers)

    history = await get_history(client, marta, household)

    assert [event["type"] for event in history["items"]] == ["deleted", "created"]
    assert history["items"][0]["task"] == {"id": task["id"], "title": "Barrer", "is_deleted": True}
    assert history["items"][0]["actor"]["display_name"] == "Marta"
    assert history["next_cursor"] is None


async def test_history_cursor_visits_every_event_once(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    tasks = [await create_task(client, marta, household["id"]) for _ in range(5)]
    moment = datetime(2026, 9, 8, tzinfo=UTC)
    for task in tasks:
        await date_events(task, moment, TaskEventType.CREATED)

    seen: list[str] = []
    cursor: dict[str, str] = {}
    while True:
        page = await get_history(client, marta, household, limit="2", **cursor)
        seen += [event["task"]["id"] for event in page["items"]]
        if page["next_cursor"] is None:
            break
        cursor = {"cursor": page["next_cursor"]}

    assert len(seen) == 5
    assert set(seen) == {task["id"] for task in tasks}


async def test_history_filters_by_local_day_type_and_person(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    sunday_night = await create_task(
        client, marta, household["id"], title="Domingo", assignee_user_ids=[pablo.user_id]
    )
    monday = await create_task(client, marta, household["id"], title="Lunes")
    await client.delete(
        f"/households/{household['id']}/tasks/{monday['id']}", headers=marta.headers
    )
    both = (TaskEventType.CREATED, TaskEventType.DELETED)
    await date_events(sunday_night, datetime(2026, 9, 14, 2, tzinfo=UTC), *both)
    await date_events(monday, datetime(2026, 9, 14, 3, tzinfo=UTC), *both)

    async def found(**params: str) -> list[tuple[str, str]]:
        page = await get_history(client, marta, household, **params)
        return [(event["task"]["title"], event["type"]) for event in page["items"]]

    assert await found(to="2026-09-13") == [("Domingo", "created")]
    assert sorted(await found(**{"from": "2026-09-14"})) == [
        ("Lunes", "created"),
        ("Lunes", "deleted"),
    ]
    assert await found(types="deleted,completed") == [("Lunes", "deleted")]
    assert await found(user_id=pablo.user_id) == [("Domingo", "created")]
    assert len(await found(user_id=marta.user_id)) == 3


@pytest.mark.parametrize(
    "params",
    [
        {"types": "created,unknown"},
        {"cursor": "nope"},
        {"user_id": "me"},
        {"from": "2026-02-01", "to": "2026-01-31"},
    ],
)
async def test_history_rejects_invalid_filters(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any], params: dict[str, str]
) -> None:
    response = await client.get(
        f"/households/{household['id']}/history", params=params, headers=marta.headers
    )
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


async def test_statistics_and_history_are_hidden_from_outsiders(
    client: AsyncClient, sms: Any, household: dict[str, Any]
) -> None:
    outsider = await register_user(client, sms, phone="+56987652222", name="Olga")
    for path in ("statistics", "history"):
        response = await client.get(
            f"/households/{household['id']}/{path}",
            params={"period": "week"},
            headers=outsider.headers,
        )
        assert response.status_code == 404
        assert response.json()["error"]["code"] == "HOUSEHOLD_NOT_FOUND"
