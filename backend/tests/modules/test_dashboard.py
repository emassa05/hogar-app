from datetime import date, timedelta
from typing import Any

import pytest
from httpx import AsyncClient

from app.common.clock import today_in, utc_now
from tests.factories import (
    RegisteredUser,
    add_capacity,
    complete_participation_at,
    create_household,
    create_task,
    idempotency_headers,
    join_household,
    register_user,
)

TIMEZONE = "America/Santiago"


def today(timezone: str = TIMEZONE) -> date:
    return today_in(timezone)


def in_days(days: int) -> str:
    return (today() + timedelta(days=days)).isoformat()


def titles(tasks: list[dict[str, Any]]) -> list[str]:
    return [task["title"] for task in tasks]


async def get_dashboard(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any]
) -> dict[str, Any]:
    response = await client.get(f"/households/{household['id']}/dashboard", headers=user.headers)
    assert response.status_code == 200, response.text
    return dict(response.json())


@pytest.fixture
async def household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta, timezone=TIMEZONE)
    await join_household(client, pablo, marta, household["id"])
    return household


async def test_empty_dashboard(
    client: AsyncClient, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    body = await get_dashboard(client, pablo, household)

    monday = today() - timedelta(days=today().weekday())
    assert body["household"] == {
        "id": household["id"],
        "name": "Casa Los Robles",
        "my_role": "member",
        "member_count": 2,
        "created_at": household["created_at"],
    }
    assert body["week"] == {
        "start": monday.isoformat(),
        "end": (monday + timedelta(days=6)).isoformat(),
    }
    assert body["my_load"]["capacity_percent"] is None
    assert body["my_load"]["planned"]["load_index"] == 0
    assert body["overdue"] == body["today"] == body["available"] == []


async def test_my_load_only_counts_my_week(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    monday = today() - timedelta(days=today().weekday())
    await add_capacity(household, monday, (marta, 65), (pablo, 35))
    mine = await create_task(
        client, marta, household["id"], due_date=in_days(0), assignee_user_ids=[marta.user_id]
    )
    await create_task(
        client, marta, household["id"], due_date=in_days(0), assignee_user_ids=[pablo.user_id]
    )
    await create_task(
        client, marta, household["id"], due_date=in_days(7), assignee_user_ids=[marta.user_id]
    )
    await complete_participation_at(mine, utc_now(), 0, 50)

    my_load = (await get_dashboard(client, marta, household))["my_load"]

    assert my_load["capacity_percent"] == 65
    assert my_load["planned"]["occurrence_count"] == 1
    assert my_load["planned"]["load_index"] == 75
    assert my_load["completed"]["duration_minutes"] == 50
    assert my_load["completed"]["load_index"] == 125


async def test_overdue_and_today_only_show_my_open_tasks(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    mine = {"assignee_user_ids": [marta.user_id], "due_time": None}
    for title, days in (("Ayer", -1), ("Hoy", 0), ("Mañana", 1)):
        await create_task(
            client, marta, household["id"], title=title, due_date=in_days(days), **mine
        )
    await create_task(
        client,
        marta,
        household["id"],
        title="De Pablo",
        due_date=in_days(0),
        assignee_user_ids=[pablo.user_id],
    )
    finished = await create_task(
        client, marta, household["id"], title="Hecha", due_date=in_days(0), **mine
    )
    await complete_participation_at(finished, utc_now())

    body = await get_dashboard(client, marta, household)

    assert titles(body["overdue"]) == ["Ayer"]
    assert body["overdue"][0]["status"] == "overdue"
    assert titles(body["today"]) == ["Hoy"]


async def test_shared_task_leaves_my_lists_once_my_part_is_done(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    for title, days in (("Ordenar", 0), ("Barrer", -1)):
        task = await create_task(
            client,
            marta,
            household["id"],
            title=title,
            kind="shared",
            due_date=in_days(days),
            due_time=None,
            assignee_user_ids=[marta.user_id, pablo.user_id],
        )
        participation_id = task["participations"][0]["id"]
        completed = await client.post(
            f"/households/{household['id']}/tasks/{task['id']}"
            f"/participations/{participation_id}/completion",
            json={},
            headers=idempotency_headers(marta),
        )
        assert completed.status_code == 200, completed.text

    mine = await get_dashboard(client, marta, household)
    theirs = await get_dashboard(client, pablo, household)

    assert mine["overdue"] == mine["today"] == []
    assert titles(theirs["overdue"]) == ["Barrer"]
    assert titles(theirs["today"]) == ["Ordenar"]


async def test_available_tasks_window_and_own_participations(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    for title, days in (("Atrasada", -3), ("En siete", 7), ("En ocho", 8)):
        await create_task(client, marta, household["id"], title=title, due_date=in_days(days))
    await create_task(
        client,
        marta,
        household["id"],
        title="Ya participo",
        kind="shared",
        due_date=in_days(1),
        assignee_user_ids=[marta.user_id],
    )

    body = await get_dashboard(client, marta, household)

    assert titles(body["available"]) == ["Atrasada", "En siete"]


async def test_available_is_limited_to_twenty_after_discarding_own_tasks(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setattr("app.modules.dashboard.service.PAGE_SIZE", 5)
    for index in range(27):
        shared = {"kind": "shared", "assignee_user_ids": [marta.user_id]} if index < 6 else {}
        await create_task(
            client,
            marta,
            household["id"],
            title=f"Tarea {index:02}",
            due_date=in_days(1),
            due_time=f"{index // 4:02}:{index % 4 * 15:02}",
            **shared,
        )

    body = await get_dashboard(client, marta, household)

    assert titles(body["available"]) == [f"Tarea {index:02}" for index in range(6, 26)]


async def test_today_follows_the_household_timezone(
    client: AsyncClient, marta: RegisteredUser
) -> None:
    household = await create_household(client, marta, timezone="Pacific/Kiritimati")
    local_today = today("Pacific/Kiritimati")
    await create_task(
        client,
        marta,
        household["id"],
        due_date=local_today.isoformat(),
        due_time=None,
        assignee_user_ids=[marta.user_id],
    )
    await create_task(
        client,
        marta,
        household["id"],
        due_date=(local_today - timedelta(days=1)).isoformat(),
        due_time=None,
        assignee_user_ids=[marta.user_id],
    )

    body = await get_dashboard(client, marta, household)

    assert [task["due_date"] for task in body["today"]] == [local_today.isoformat()]
    assert len(body["overdue"]) == 1


async def test_dashboard_generates_pending_routine_occurrences(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    await client.post(
        f"/households/{household['id']}/routines",
        json={
            "title": "Regar",
            "category_key": "cleaning",
            "estimated_duration_minutes": 10,
            "effort": 1,
            "mental_load": 1,
            "recurrence": {"frequency": "daily"},
            "assignment": {"mode": "fixed", "member_ids": [marta.user_id]},
        },
        headers=idempotency_headers(marta),
    )

    body = await get_dashboard(client, marta, household)

    assert titles(body["today"]) == ["Regar"]


async def test_dashboard_updates_the_active_household(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    other = await create_household(client, marta, name="Casa de playa")

    async def active() -> str:
        return str(
            (await client.get("/users/me", headers=marta.headers)).json()["active_household_id"]
        )

    assert await active() == other["id"]
    await get_dashboard(client, marta, household)
    assert await active() == household["id"]


async def test_dashboard_is_hidden_from_outsiders(
    client: AsyncClient, sms: Any, household: dict[str, Any]
) -> None:
    outsider = await register_user(client, sms, phone="+56987652222", name="Olga")
    response = await client.get(
        f"/households/{household['id']}/dashboard", headers=outsider.headers
    )
    assert response.status_code == 404
    assert response.json()["error"]["code"] == "HOUSEHOLD_NOT_FOUND"
    profile = await client.get("/users/me", headers=outsider.headers)
    assert profile.json()["active_household_id"] is None
