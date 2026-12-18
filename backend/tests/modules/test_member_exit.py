from typing import Any

import pytest
from httpx import AsyncClient

from tests.factories import (
    FakeSmsSender,
    RegisteredUser,
    create_household,
    create_task,
    idempotency_headers,
    join_household,
    register_user,
)


@pytest.fixture
async def lu(client: AsyncClient, sms: FakeSmsSender) -> RegisteredUser:
    return await register_user(client, sms, phone="+56987652222", name="Lu")


@pytest.fixture
async def household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, lu: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta)
    await join_household(client, pablo, marta, household["id"])
    await join_household(client, lu, marta, household["id"])
    return household


def tasks_url(household: dict[str, Any]) -> str:
    return f"/households/{household['id']}/tasks"


def swaps_url(household: dict[str, Any]) -> str:
    return f"/households/{household['id']}/swap-requests"


async def task_for(
    client: AsyncClient,
    household: dict[str, Any],
    admin: RegisteredUser,
    owners: list[RegisteredUser],
    title: str,
    **overrides: object,
) -> dict[str, Any]:
    return await create_task(
        client,
        admin,
        household["id"],
        title=title,
        assignee_user_ids=[owner.user_id for owner in owners],
        **overrides,
    )


async def fetch_task(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], task: dict[str, Any]
) -> dict[str, Any]:
    response = await client.get(f"{tasks_url(household)}/{task['id']}", headers=user.headers)
    assert response.status_code == 200, response.text
    return dict(response.json())


def assignees(task: dict[str, Any]) -> list[str | None]:
    return [
        participation["assignee"]["user_id"] if participation["assignee"] else None
        for participation in task["participations"]
    ]


async def complete(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], task: dict[str, Any]
) -> None:
    response = await client.post(
        f"{tasks_url(household)}/{task['id']}/participations/"
        f"{task['participations'][0]['id']}/completion",
        json={},
        headers=idempotency_headers(user),
    )
    assert response.status_code == 200, response.text


async def propose(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], **payload: Any
) -> dict[str, Any]:
    response = await client.post(
        swaps_url(household), json=payload, headers=idempotency_headers(user)
    )
    assert response.status_code == 201, response.text
    return dict(response.json())


async def swap_status(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], request: dict[str, Any]
) -> dict[str, Any]:
    response = await client.get(f"{swaps_url(household)}/{request['id']}", headers=user.headers)
    assert response.status_code == 200, response.text
    return dict(response.json())


async def leave(client: AsyncClient, user: RegisteredUser, household: dict[str, Any]) -> None:
    response = await client.post(f"/households/{household['id']}/leave", headers=user.headers)
    assert response.status_code == 204, response.text


async def remove(
    client: AsyncClient, admin: RegisteredUser, household: dict[str, Any], user: RegisteredUser
) -> None:
    response = await client.delete(
        f"/households/{household['id']}/members/{user.user_id}", headers=admin.headers
    )
    assert response.status_code == 204, response.text


async def notification_titles(client: AsyncClient, user: RegisteredUser) -> list[str]:
    response = await client.get("/notifications", headers=user.headers)
    assert response.status_code == 200, response.text
    return [item["title"] for item in response.json()["items"]]


@pytest.mark.parametrize("exit_by", ["leave", "removal"])
async def test_exit_frees_pending_participations(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
    exit_by: str,
) -> None:
    individual = await task_for(client, household, marta, [pablo], "Sacar la basura")
    shared = await task_for(
        client, household, marta, [pablo, lu], "Limpiar la cocina", kind="shared"
    )
    others = await task_for(client, household, marta, [lu], "Regar las plantas")

    if exit_by == "leave":
        await leave(client, pablo, household)
    else:
        await remove(client, marta, household, pablo)

    assert assignees(await fetch_task(client, marta, household, individual)) == [None]
    assert assignees(await fetch_task(client, marta, household, shared)) == [None, lu.user_id]
    assert assignees(await fetch_task(client, marta, household, others)) == [lu.user_id]


async def test_freed_task_can_be_taken_by_remaining_member(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    task = await task_for(client, household, marta, [pablo], "Sacar la basura")
    await leave(client, pablo, household)

    response = await client.post(
        f"{tasks_url(household)}/{task['id']}/participations/"
        f"{task['participations'][0]['id']}/take",
        headers=idempotency_headers(lu),
    )

    assert response.status_code == 200, response.text
    assert assignees(response.json()) == [lu.user_id]


async def test_exit_keeps_completed_participations_and_records_release(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    done = await task_for(client, household, marta, [pablo], "Hacer la cama")
    await complete(client, pablo, household, done)
    pending = await task_for(client, household, marta, [pablo], "Sacar la basura")

    await remove(client, marta, household, pablo)

    assert assignees(await fetch_task(client, marta, household, done)) == [pablo.user_id]
    events = await client.get(
        f"{tasks_url(household)}/{pending['id']}/events", headers=marta.headers
    )
    released = [event for event in events.json()["items"] if event["type"] == "released"]
    assert len(released) == 1
    assert released[0]["actor"]["user_id"] == marta.user_id
    assert released[0]["data"] == {
        "participation_id": pending["participations"][0]["id"],
        "from_user_id": pablo.user_id,
        "reason": "member_left",
    }


async def test_exit_only_frees_work_in_the_left_household(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    other = await create_household(client, pablo, name="Departamento centro")
    own = await task_for(client, other, pablo, [pablo], "Lavar la ropa")

    await leave(client, pablo, household)

    assert assignees(await fetch_task(client, pablo, other, own)) == [pablo.user_id]


async def test_exit_cancels_pending_swaps_of_the_member(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    pablo_task = await task_for(client, household, marta, [pablo], "Sacar la basura")
    pablo_other = await task_for(client, household, marta, [pablo], "Pasear al perro")
    lu_task = await task_for(client, household, marta, [lu], "Regar las plantas")
    marta_task = await task_for(client, household, marta, [marta], "Compra semanal")
    outgoing = await propose(
        client,
        pablo,
        household,
        type="handover",
        offered_participation_id=pablo_task["participations"][0]["id"],
        recipient_user_id=lu.user_id,
    )
    incoming = await propose(
        client,
        marta,
        household,
        type="swap",
        offered_participation_id=marta_task["participations"][0]["id"],
        requested_participation_id=pablo_other["participations"][0]["id"],
    )
    unrelated = await propose(
        client,
        lu,
        household,
        type="handover",
        offered_participation_id=lu_task["participations"][0]["id"],
        recipient_user_id=marta.user_id,
    )

    await leave(client, pablo, household)

    for request in (outgoing, incoming):
        cancelled = await swap_status(client, marta, household, request)
        assert cancelled["status"] == "cancelled"
        assert cancelled["cancellation_reason"] == "member_left"
    assert (await swap_status(client, marta, household, unrelated))["status"] == "pending"
    assert "Se canceló un intercambio" in await notification_titles(client, lu)
    assert "Tu solicitud se canceló" in await notification_titles(client, marta)


async def test_exit_keeps_overdue_participations_as_history(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    overdue = await task_for(
        client, household, marta, [pablo], "Pagar la luz", due_date="2026-09-08"
    )

    await leave(client, pablo, household)

    assert assignees(await fetch_task(client, marta, household, overdue)) == [pablo.user_id]
