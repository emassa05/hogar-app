import asyncio
from datetime import UTC, date, datetime, timedelta
from typing import Any

import pytest
from httpx import AsyncClient

from app.common.clock import today_in
from app.common.config import Settings
from app.common.database import get_database
from app.main import create_app
from app.modules.notifications import due_notices
from app.modules.notifications.due_notices import run_due_notices, send_due_notices
from tests.factories import (
    FakeSmsSender,
    RegisteredUser,
    complete_participation_at,
    create_household,
    create_restriction,
    create_task,
    idempotency_headers,
    join_household,
    register_user,
    update_task,
)

TIMEZONE = "America/Santiago"
BEFORE_DUE = datetime(2026, 9, 8, 22, 0, tzinfo=UTC)
AFTER_DUE = datetime(2026, 9, 8, 23, 30, tzinfo=UTC)


async def inbox(client: AsyncClient, user: RegisteredUser, kind: str) -> list[dict[str, Any]]:
    response = await client.get("/notifications", params={"limit": 100}, headers=user.headers)
    assert response.status_code == 200, response.text
    return [item for item in response.json()["items"] if item["type"] == kind]


async def scan(now: datetime) -> None:
    async with get_database().session_factory() as session:
        await send_due_notices(session, now)


@pytest.fixture
async def lu(client: AsyncClient, sms: FakeSmsSender) -> RegisteredUser:
    return await register_user(client, sms, phone="+56987652222", name="Lu")


@pytest.fixture
async def household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, lu: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta, timezone=TIMEZONE)
    await join_household(client, pablo, marta, household["id"])
    await join_household(client, lu, marta, household["id"])
    return household


async def owned_task(
    client: AsyncClient,
    admin: RegisteredUser,
    household: dict[str, Any],
    *owners: RegisteredUser,
    **values: object,
) -> dict[str, Any]:
    return await create_task(
        client,
        admin,
        household["id"],
        assignee_user_ids=[owner.user_id for owner in owners],
        **values,
    )


async def propose(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], **payload: object
) -> dict[str, Any]:
    headers = idempotency_headers(user)
    for _ in range(2):
        response = await client.post(
            f"/households/{household['id']}/swap-requests", json=payload, headers=headers
        )
        assert response.status_code == 201, response.text
    return dict(response.json())


async def resolve(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    request: dict[str, Any],
    action: str,
) -> None:
    response = await client.post(
        f"/households/{household['id']}/swap-requests/{request['id']}/{action}",
        headers=idempotency_headers(user),
    )
    assert response.status_code == 200, response.text


async def test_swap_request_notifies_only_the_other_person_once(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    offered = await owned_task(client, marta, household, pablo, title="Cocinar")
    requested = await owned_task(client, marta, household, lu, title="Regar")
    request = await propose(
        client,
        pablo,
        household,
        type="swap",
        offered_participation_id=offered["participations"][0]["id"],
        requested_participation_id=requested["participations"][0]["id"],
    )

    [notice] = await inbox(client, lu, "swap_request")
    assert notice["title"] == "Pablo te pide un intercambio"
    assert notice["body"] == "Quiere cambiar «Cocinar» por «Regar»."
    assert notice["data"] == {"swap_request_id": request["id"]}
    assert await inbox(client, marta, "swap_request") == []
    assert await inbox(client, pablo, "swap_request") == []

    await resolve(client, lu, household, request, "accept")

    [resolved] = await inbox(client, pablo, "swap_resolved")
    assert resolved["title"] == "Lu aceptó tu solicitud"
    assert resolved["body"] == "«Cocinar» ahora es de Lu."
    assert await inbox(client, lu, "swap_resolved") == []


async def test_open_handover_notifies_only_members_who_can_take_it(
    client: AsyncClient,
    sms: FakeSmsSender,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    ana = await register_user(client, sms, phone="+56987653333", name="Ana")
    await join_household(client, ana, marta, household["id"])
    await create_restriction(client, lu, household["id"], "category", "cleaning")
    task = await owned_task(client, marta, household, pablo, marta, kind="shared")

    await propose(
        client,
        pablo,
        household,
        type="handover",
        offered_participation_id=task["participations"][0]["id"],
    )

    [notice] = await inbox(client, ana, "swap_request")
    assert notice["title"] == "Pablo pide ayuda"
    for user in (marta, pablo, lu):
        assert await inbox(client, user, "swap_request") == []


async def test_declined_handover_notifies_the_requester(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    task = await owned_task(client, marta, household, pablo, title="Cocinar")
    request = await propose(
        client,
        pablo,
        household,
        type="handover",
        offered_participation_id=task["participations"][0]["id"],
        recipient_user_id=marta.user_id,
    )
    await resolve(client, marta, household, request, "decline")

    [notice] = await inbox(client, pablo, "swap_resolved")
    assert notice["title"] == "Marta rechazó tu solicitud"
    assert notice["body"] == "«Cocinar» sigue a tu cargo."


async def test_requester_is_told_when_someone_else_cancels_the_request(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    for title in ("Eliminada", "Completada", "Retirada"):
        offered = await owned_task(client, marta, household, pablo)
        requested = await owned_task(client, marta, household, lu, title=title)
        participation_id = requested["participations"][0]["id"]
        request = await propose(
            client,
            pablo,
            household,
            type="swap",
            offered_participation_id=offered["participations"][0]["id"],
            requested_participation_id=participation_id,
        )
        task_url = f"/households/{household['id']}/tasks/{requested['id']}"
        if title == "Eliminada":
            await client.delete(task_url, headers=marta.headers)
        elif title == "Completada":
            await client.post(
                f"{task_url}/participations/{participation_id}/completion",
                json={},
                headers=idempotency_headers(lu),
            )
        else:
            await resolve(client, pablo, household, request, "cancel")

    notices = await inbox(client, pablo, "swap_resolved")
    assert [notice["body"] for notice in notices] == [
        "Se completó «Completada».",
        "Se eliminó «Eliminada».",
    ]


async def test_routine_without_candidate_sends_admins_one_summary(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    for user in (pablo, lu):
        await create_restriction(client, user, household["id"], "category", "waste")
    payload = {
        "title": "Sacar la basura",
        "category_key": "waste",
        "estimated_duration_minutes": 10,
        "effort": 2,
        "mental_load": 1,
        "recurrence": {"frequency": "daily"},
    }
    for assignment in (
        {"mode": "rotating", "member_ids": [pablo.user_id, lu.user_id]},
        {"mode": "free", "member_ids": []},
        {"mode": "rotating", "member_ids": [pablo.user_id, marta.user_id]},
    ):
        response = await client.post(
            f"/households/{household['id']}/routines",
            json={**payload, "assignment": assignment},
            headers=idempotency_headers(marta),
        )
        assert response.status_code == 201, response.text

    [notice] = await inbox(client, marta, "routine_without_candidate")
    assert notice["title"] == "«Sacar la basura» quedó sin responsable"
    first_day = f"{today_in(TIMEZONE):%d-%m-%Y}"
    assert notice["body"] == f"Nadie puede asumirla en 28 fechas, desde el {first_day}."
    assert set(notice["data"]) == {"routine_id", "task_id"}
    assert await inbox(client, pablo, "routine_without_candidate") == []


async def test_due_notice_reaches_each_pending_assignee_once(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    task = await owned_task(
        client,
        marta,
        household,
        marta,
        pablo,
        lu,
        title="Ordenar",
        kind="shared",
        due_date="2026-09-08",
    )
    await complete_participation_at(task, BEFORE_DUE, 2, finishes_task=False)
    await scan(BEFORE_DUE)
    assert await inbox(client, marta, "task_due") == []

    await scan(AFTER_DUE)
    await scan(AFTER_DUE + timedelta(minutes=1))

    for user in (marta, pablo):
        [notice] = await inbox(client, user, "task_due")
        assert notice["title"] == "«Ordenar» quedó atrasada"
        assert notice["body"] == "Venció el 08-09-2026 a las 20:00."
        assert notice["data"] == {"task_id": task["id"]}
    assert await inbox(client, lu, "task_due") == []


async def test_tasks_already_overdue_when_activated_are_not_announced(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    await owned_task(client, marta, household, marta, due_date="2026-09-08")

    await scan(AFTER_DUE)
    await scan(AFTER_DUE + timedelta(days=1))

    assert await inbox(client, marta, "task_due") == []


async def test_due_notice_catches_up_after_downtime_and_skips_closed_tasks(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    kept = await owned_task(
        client, marta, household, marta, title="Vigente", due_date="2026-09-09", due_time=None
    )
    deleted = await owned_task(client, marta, household, marta, due_date="2026-09-09")
    await update_task(deleted, deleted_at=BEFORE_DUE)
    await owned_task(client, marta, household, pablo, due_date="2026-09-09")
    await client.post(f"/households/{household['id']}/leave", headers=pablo.headers)

    await scan(BEFORE_DUE)
    await scan(datetime(2026, 9, 10, 2, 59, tzinfo=UTC))
    assert len(await inbox(client, marta, "task_due")) == 0
    await scan(BEFORE_DUE + timedelta(days=5))

    [notice] = await inbox(client, marta, "task_due")
    assert notice["data"] == {"task_id": kept["id"]}
    assert notice["body"] == "Venció el 09-09-2026."
    assert await inbox(client, pablo, "task_due") == []


async def test_rescheduled_task_is_announced_again_when_it_expires_again(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await owned_task(client, marta, household, marta, due_date="2026-09-08")
    await scan(BEFORE_DUE)
    await scan(AFTER_DUE)
    await update_task(task, due_date=date(2026, 9, 10))
    await scan(AFTER_DUE + timedelta(days=2))

    assert len(await inbox(client, marta, "task_due")) == 2


async def test_concurrent_scans_do_not_duplicate_notices(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    await owned_task(client, marta, household, marta, due_date="2026-09-08")
    await scan(BEFORE_DUE)

    await asyncio.gather(*(scan(AFTER_DUE) for _ in range(5)))

    assert len(await inbox(client, marta, "task_due")) == 1


async def test_loop_survives_a_failed_scan_and_stops_when_cancelled(
    monkeypatch: pytest.MonkeyPatch, client: AsyncClient
) -> None:
    calls = 0
    recovered = asyncio.Event()

    async def flaky_scan(*_: object) -> None:
        nonlocal calls
        calls += 1
        if calls == 1:
            raise RuntimeError("database unavailable")
        recovered.set()

    monkeypatch.setattr(due_notices, "send_due_notices", flaky_scan)
    loop = asyncio.create_task(run_due_notices(get_database().session_factory, 0))
    await asyncio.wait_for(recovered.wait(), timeout=5)
    loop.cancel()
    with pytest.raises(asyncio.CancelledError):
        await loop


async def test_lifespan_starts_and_stops_the_loop(
    settings: Settings, monkeypatch: pytest.MonkeyPatch
) -> None:
    started, stopped = asyncio.Event(), asyncio.Event()

    async def fake_loop(*_: object) -> None:
        started.set()
        try:
            await asyncio.sleep(3600)
        finally:
            stopped.set()

    class FakeDatabase:
        session_factory = None

        async def dispose(self) -> None:
            assert stopped.is_set()

    monkeypatch.setattr("app.main.init_database", lambda _: FakeDatabase())
    monkeypatch.setattr("app.main.init_rate_limiter", lambda _: None)
    monkeypatch.setattr("app.main.run_due_notices", fake_loop)
    application = create_app(settings.model_copy(update={"due_notices_enabled": True}))
    async with application.router.lifespan_context(application):
        await asyncio.wait_for(started.wait(), timeout=5)
    assert stopped.is_set()
