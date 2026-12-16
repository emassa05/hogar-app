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


async def assigned_task(
    client: AsyncClient,
    household: dict[str, Any],
    admin: RegisteredUser,
    owner: RegisteredUser,
    title: str,
) -> dict[str, Any]:
    return await create_task(
        client, admin, household["id"], title=title, assignee_user_ids=[owner.user_id]
    )


def participation(task: dict[str, Any]) -> str:
    return str(task["participations"][0]["id"])


def swaps_url(household: dict[str, Any]) -> str:
    return f"/households/{household['id']}/swap-requests"


async def propose(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], **payload: Any
) -> dict[str, Any]:
    response = await client.post(
        swaps_url(household), json=payload, headers=idempotency_headers(user)
    )
    assert response.status_code == 201, response.text
    body: dict[str, Any] = response.json()
    return body


async def act(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    request: dict[str, Any],
    action: str,
) -> Any:
    return await client.post(
        f"{swaps_url(household)}/{request['id']}/{action}", headers=idempotency_headers(user)
    )


async def assignee_of(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], task: dict[str, Any]
) -> str | None:
    response = await client.get(
        f"/households/{household['id']}/tasks/{task['id']}", headers=user.headers
    )
    assignee = response.json()["participations"][0]["assignee"]
    return assignee["user_id"] if assignee else None


async def test_swap_is_applied_when_the_other_person_accepts(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    shopping = await assigned_task(client, household, marta, marta, "Compra semanal")
    bathroom = await assigned_task(client, household, marta, pablo, "Limpiar el baño")

    request = await propose(
        client,
        marta,
        household,
        type="swap",
        offered_participation_id=participation(shopping),
        requested_participation_id=participation(bathroom),
        message="El sábado tengo médico, ¿te va el cambio?",
    )

    assert request["status"] == "pending"
    assert request["recipient"]["display_name"] == "Pablo"
    assert request["offered"]["title"] == "Compra semanal"
    assert request["offered"]["assignee"]["display_name"] == "Marta"
    assert request["requested"]["title"] == "Limpiar el baño"
    incoming = await client.get(
        swaps_url(household), params={"direction": "incoming"}, headers=pablo.headers
    )
    assert [item["id"] for item in incoming.json()["items"]] == [request["id"]]
    outgoing = await client.get(
        swaps_url(household), params={"direction": "incoming"}, headers=marta.headers
    )
    assert outgoing.json()["items"] == []
    assert await assignee_of(client, marta, household, shopping) == marta.user_id

    accepted = await act(client, pablo, household, request, "accept")

    assert accepted.status_code == 200, accepted.text
    assert accepted.json()["status"] == "accepted"
    assert accepted.json()["resolved_by"]["display_name"] == "Pablo"
    assert await assignee_of(client, marta, household, shopping) == pablo.user_id
    assert await assignee_of(client, marta, household, bathroom) == marta.user_id
    events = await client.get(
        f"/households/{household['id']}/tasks/{shopping['id']}/events", headers=marta.headers
    )
    assert events.json()["items"][-1]["type"] == "swapped"


async def test_open_handover_can_be_taken_by_anyone_else(
    client: AsyncClient,
    marta: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    shopping = await assigned_task(client, household, marta, marta, "Compra semanal")
    request = await propose(
        client, marta, household, type="handover", offered_participation_id=participation(shopping)
    )
    assert request["recipient"] is None
    assert request["requested"] is None

    own = await act(client, marta, household, request, "accept")
    assert own.status_code == 403
    declined = await act(client, lu, household, request, "decline")
    assert declined.status_code == 403

    accepted = await act(client, lu, household, request, "accept")
    assert accepted.status_code == 200, accepted.text
    assert accepted.json()["recipient"]["display_name"] == "Lu"
    assert await assignee_of(client, marta, household, shopping) == lu.user_id


async def test_recipient_declines_a_directed_handover(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    shopping = await assigned_task(client, household, marta, marta, "Compra semanal")
    request = await propose(
        client,
        marta,
        household,
        type="handover",
        offered_participation_id=participation(shopping),
        recipient_user_id=pablo.user_id,
    )

    stranger = await act(client, lu, household, request, "accept")
    assert stranger.status_code == 403
    declined = await act(client, pablo, household, request, "decline")
    assert declined.json()["status"] == "declined"
    again = await act(client, pablo, household, request, "accept")
    assert again.status_code == 409
    assert again.json()["error"]["code"] == "SWAP_REQUEST_NOT_PENDING"
    assert await assignee_of(client, marta, household, shopping) == marta.user_id


async def test_requester_cancels(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    shopping = await assigned_task(client, household, marta, marta, "Compra semanal")
    request = await propose(
        client, marta, household, type="handover", offered_participation_id=participation(shopping)
    )

    forbidden = await act(client, pablo, household, request, "cancel")
    cancelled = await act(client, marta, household, request, "cancel")

    assert forbidden.status_code == 403
    assert cancelled.json()["status"] == "cancelled"
    assert cancelled.json()["cancellation_reason"] == "requester"


async def test_invalid_proposals_are_rejected(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    mine = await assigned_task(client, household, marta, marta, "Compra semanal")
    theirs = await assigned_task(client, household, marta, pablo, "Limpiar el baño")
    free = await create_task(client, marta, household["id"], assignee_user_ids=[])

    not_mine = await client.post(
        swaps_url(household),
        json={"type": "handover", "offered_participation_id": participation(theirs)},
        headers=idempotency_headers(marta),
    )
    assert not_mine.json()["error"]["code"] == "PARTICIPATION_NOT_OWNED"

    unassigned = await client.post(
        swaps_url(household),
        json={
            "type": "swap",
            "offered_participation_id": participation(mine),
            "requested_participation_id": participation(free),
        },
        headers=idempotency_headers(marta),
    )
    assert unassigned.json()["error"]["code"] == "PARTICIPATION_NOT_AVAILABLE"

    missing = await client.post(
        swaps_url(household),
        json={"type": "swap", "offered_participation_id": participation(mine)},
        headers=idempotency_headers(marta),
    )
    assert missing.status_code == 422

    await propose(
        client, marta, household, type="handover", offered_participation_id=participation(mine)
    )
    duplicate = await client.post(
        swaps_url(household),
        json={
            "type": "swap",
            "offered_participation_id": participation(theirs),
            "requested_participation_id": participation(mine),
        },
        headers=idempotency_headers(pablo),
    )
    assert duplicate.status_code == 409
    assert duplicate.json()["error"]["code"] == "CONFLICT"


async def test_completing_or_deleting_a_task_cancels_pending_requests(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    shopping = await assigned_task(client, household, marta, marta, "Compra semanal")
    bathroom = await assigned_task(client, household, marta, pablo, "Limpiar el baño")
    completed = await propose(
        client, marta, household, type="handover", offered_participation_id=participation(shopping)
    )
    deleted = await propose(
        client, pablo, household, type="handover", offered_participation_id=participation(bathroom)
    )

    await client.post(
        f"/households/{household['id']}/tasks/{shopping['id']}/participations/"
        f"{participation(shopping)}/completion",
        json={"actual_duration_minutes": 30},
        headers=idempotency_headers(marta),
    )
    await client.delete(
        f"/households/{household['id']}/tasks/{bathroom['id']}", headers=marta.headers
    )

    first = await client.get(f"{swaps_url(household)}/{completed['id']}", headers=marta.headers)
    second = await client.get(f"{swaps_url(household)}/{deleted['id']}", headers=marta.headers)
    assert first.json()["cancellation_reason"] == "task_completed"
    assert second.json()["status"] == "cancelled"
    assert second.json()["cancellation_reason"] == "task_deleted"
