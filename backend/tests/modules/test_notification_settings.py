import asyncio
import uuid
from datetime import UTC, datetime, time, timedelta
from typing import Any

import pytest
from httpx import AsyncClient

from app.common.database import get_database
from app.modules.notifications.due_notices import send_due_notices
from app.modules.notifications.settings_service import default_settings, is_quiet
from tests.factories import (
    RegisteredUser,
    create_household,
    create_task,
    join_household,
    update_task,
)

URL = "/users/me/notification-settings"
DEFAULTS: dict[str, Any] = {
    "muted": False,
    "muted_types": [],
    "quiet_hours": None,
    "reminder_lead_minutes": 60,
}
DUE = datetime(2026, 9, 8, 23, 0, tzinfo=UTC)
MINUTE = timedelta(minutes=1)


async def save(client: AsyncClient, user: RegisteredUser, **values: object) -> dict[str, Any]:
    response = await client.put(URL, json={**DEFAULTS, **values}, headers=user.headers)
    assert response.status_code == 200, response.text
    return dict(response.json())


async def received(client: AsyncClient, user: RegisteredUser) -> list[str]:
    response = await client.get("/notifications", headers=user.headers)
    return [item["type"] for item in response.json()["items"]]


async def scan(*moments: datetime) -> None:
    for now in moments:
        async with get_database().session_factory() as session:
            await send_due_notices(session, now)


@pytest.fixture
async def task(client: AsyncClient, marta: RegisteredUser) -> dict[str, Any]:
    household = await create_household(client, marta, timezone="America/Santiago")
    return await create_task(
        client,
        marta,
        household["id"],
        title="Ordenar",
        assignee_user_ids=[marta.user_id],
        due_date="2026-09-08",
        due_time="20:00",
    )


async def test_settings_start_with_defaults_and_belong_to_each_user(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> None:
    assert (await client.get(URL, headers=marta.headers)).json() == DEFAULTS
    values = {
        "muted": True,
        "muted_types": ["swap_resolved", "task_due"],
        "quiet_hours": {"start": "22:00", "end": "07:00"},
        "reminder_lead_minutes": None,
    }

    assert await save(client, marta, **values) == values
    assert (await client.get(URL, headers=marta.headers)).json() == values
    assert (await client.get(URL, headers=pablo.headers)).json() == DEFAULTS
    assert await save(client, marta) == DEFAULTS


async def test_settings_require_authentication(client: AsyncClient) -> None:
    assert (await client.get(URL)).status_code == 401
    assert (await client.put(URL, json=DEFAULTS)).status_code == 401


@pytest.mark.parametrize(
    "change",
    [
        {"muted": None},
        {"muted_types": ["unknown"]},
        {"quiet_hours": {"start": "22:00"}},
        {"quiet_hours": {"start": "25:00", "end": "07:00"}},
        {"reminder_lead_minutes": 4},
        {"reminder_lead_minutes": 10081},
    ],
)
async def test_invalid_settings_are_rejected(
    client: AsyncClient, marta: RegisteredUser, change: dict[str, Any]
) -> None:
    response = await client.put(URL, json={**DEFAULTS, **change}, headers=marta.headers)
    assert response.status_code == 422
    assert (await client.get(URL, headers=marta.headers)).json() == DEFAULTS


async def test_concurrent_first_saves_do_not_fail(
    client: AsyncClient, marta: RegisteredUser
) -> None:
    await asyncio.gather(
        *(save(client, marta, reminder_lead_minutes=lead) for lead in (5, 10, 15, 20))
    )


@pytest.mark.parametrize(
    ("change", "expected"),
    [
        ({}, ["member_joined"]),
        ({"muted": True}, []),
        ({"muted_types": ["member_joined"]}, []),
        ({"muted_types": ["task_due"]}, ["member_joined"]),
        ({"quiet_hours": {"start": "00:00", "end": "23:59"}}, []),
    ],
)
async def test_settings_decide_whether_a_notification_is_created(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    monkeypatch: pytest.MonkeyPatch,
    change: dict[str, Any],
    expected: list[str],
) -> None:
    household = await create_household(client, marta)
    await save(client, marta, **change)
    monkeypatch.setattr(
        "app.modules.notifications.service.utc_now", lambda: datetime(2026, 9, 8, 15, tzinfo=UTC)
    )
    await join_household(client, pablo, marta, household["id"])
    assert await received(client, marta) == expected


@pytest.mark.parametrize(
    ("start", "end", "moment", "quiet"),
    [
        ("22:00", "07:00", "21:59", False),
        ("22:00", "07:00", "22:00", True),
        ("22:00", "07:00", "03:00", True),
        ("22:00", "07:00", "07:00", False),
        ("13:00", "15:00", "14:59", True),
        ("13:00", "15:00", "15:00", False),
        ("13:00", "13:00", "13:00", False),
    ],
)
def test_quiet_hours_can_cross_midnight(start: str, end: str, moment: str, quiet: bool) -> None:
    settings = default_settings(uuid.uuid4())
    settings.quiet_start = time.fromisoformat(start)
    settings.quiet_end = time.fromisoformat(end)
    local_moment = datetime.combine(DUE.date(), time.fromisoformat(moment))
    assert is_quiet(settings, local_moment) is quiet


@pytest.mark.parametrize("lead", [60, 1440, 10080])
async def test_reminder_arrives_once_at_the_chosen_time(
    client: AsyncClient, marta: RegisteredUser, task: dict[str, Any], lead: int
) -> None:
    await save(client, marta, reminder_lead_minutes=lead)
    moment = DUE - timedelta(minutes=lead)
    await scan(moment - 2 * MINUTE, moment - MINUTE)
    assert await received(client, marta) == []

    await scan(moment, moment + MINUTE)

    response = await client.get("/notifications", headers=marta.headers)
    [reminder] = response.json()["items"]
    assert reminder["type"] == "task_reminder"
    assert reminder["title"] == "«Ordenar» vence pronto"
    assert reminder["body"] == "Vence el 08-09-2026 a las 20:00."
    assert reminder["data"] == {"task_id": task["id"]}
    await scan(DUE)
    assert sorted(await received(client, marta)) == ["task_due", "task_reminder"]


@pytest.mark.parametrize(
    ("change", "expected"),
    [
        ({"reminder_lead_minutes": None}, ["task_due"]),
        ({"muted_types": ["task_reminder"]}, ["task_due"]),
        ({"muted_types": ["task_due"]}, ["task_reminder"]),
        ({"muted": True}, []),
        ({"quiet_hours": {"start": "18:30", "end": "19:30"}}, ["task_due"]),
        ({"quiet_hours": {"start": "19:30", "end": "07:00"}}, ["task_reminder"]),
    ],
)
async def test_settings_filter_task_notices_without_postponing_them(
    client: AsyncClient,
    marta: RegisteredUser,
    task: dict[str, Any],
    change: dict[str, Any],
    expected: list[str],
) -> None:
    await save(client, marta, **change)
    await scan(DUE - timedelta(hours=2), DUE - timedelta(hours=1), DUE, DUE + timedelta(days=1))
    assert await received(client, marta) == expected


async def test_late_scan_skips_reminders_of_expired_tasks(
    client: AsyncClient, marta: RegisteredUser, task: dict[str, Any]
) -> None:
    await scan(DUE - timedelta(hours=2), DUE + MINUTE)
    assert await received(client, marta) == ["task_due"]


async def test_deleted_task_is_not_reminded(
    client: AsyncClient, marta: RegisteredUser, task: dict[str, Any]
) -> None:
    await update_task(task, deleted_at=DUE - timedelta(hours=3))
    await scan(DUE - timedelta(hours=2), DUE - timedelta(minutes=30))
    assert await received(client, marta) == []
