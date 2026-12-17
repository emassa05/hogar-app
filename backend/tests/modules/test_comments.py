from typing import Any

import pytest
from httpx import AsyncClient

from tests.factories import (
    RegisteredUser,
    create_household,
    create_task,
    idempotency_headers,
    join_household,
)


@pytest.fixture
async def household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta)
    await join_household(client, pablo, marta, household["id"])
    return household


@pytest.fixture
async def task(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> dict[str, Any]:
    return await create_task(client, marta, household["id"])


def comments_url(household: dict[str, Any], task: dict[str, Any]) -> str:
    return f"/households/{household['id']}/tasks/{task['id']}/comments"


async def comment(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
    text: str = "Dejé el detergente nuevo en el armario de arriba.",
) -> dict[str, Any]:
    response = await client.post(
        comments_url(household, task), data={"text": text}, headers=idempotency_headers(user)
    )
    assert response.status_code == 201, response.text
    body: dict[str, Any] = response.json()
    return body


async def test_members_comment_and_list_oldest_first(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
) -> None:
    first = await comment(client, pablo, household, task)
    await comment(client, marta, household, task, "  Vale. Si no llueve, tiendo yo.  ")

    assert first["author"]["display_name"] == "Pablo"
    assert first["status"] == "visible"
    assert first["photos"] == []
    assert first["edited_at"] is None
    assert first["moderation"] is None
    response = await client.get(comments_url(household, task), headers=marta.headers)
    assert response.status_code == 200
    assert [item["text"] for item in response.json()["items"]] == [
        "Dejé el detergente nuevo en el armario de arriba.",
        "Vale. Si no llueve, tiendo yo.",
    ]


async def test_comments_are_paginated(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
) -> None:
    for number in range(3):
        await comment(client, marta, household, task, f"Nota {number}")

    first = await client.get(
        comments_url(household, task), params={"limit": 2}, headers=marta.headers
    )
    second = await client.get(
        comments_url(household, task),
        params={"limit": 2, "cursor": first.json()["next_cursor"]},
        headers=marta.headers,
    )

    assert [item["text"] for item in first.json()["items"]] == ["Nota 0", "Nota 1"]
    assert [item["text"] for item in second.json()["items"]] == ["Nota 2"]
    assert second.json()["next_cursor"] is None


async def test_completed_tasks_can_be_commented(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
) -> None:
    task = await create_task(client, marta, household["id"], assignee_user_ids=[marta.user_id])
    [participation] = task["participations"]
    completed = await client.post(
        f"/households/{household['id']}/tasks/{task['id']}/participations/{participation['id']}/completion",
        json={"actual_duration_minutes": 20},
        headers=idempotency_headers(marta),
    )
    assert completed.status_code == 200, completed.text

    await comment(client, marta, household, task)


@pytest.mark.parametrize("text", ["", "   ", "x" * 1001])
async def test_invalid_text_is_rejected(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
    text: str,
) -> None:
    response = await client.post(
        comments_url(household, task), data={"text": text}, headers=idempotency_headers(marta)
    )

    assert response.status_code == 422


async def test_photos_are_not_accepted_yet(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
) -> None:
    response = await client.post(
        comments_url(household, task),
        data={"text": "Mira"},
        files={"photos": ("photo.png", b"\x89PNG", "image/png")},
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 415
    assert response.json()["error"]["code"] == "UNSUPPORTED_MEDIA_TYPE"


async def test_comment_is_idempotent(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
) -> None:
    headers = idempotency_headers(marta)
    first = await client.post(comments_url(household, task), data={"text": "Hola"}, headers=headers)
    second = await client.post(
        comments_url(household, task), data={"text": "Hola"}, headers=headers
    )
    listed = await client.get(comments_url(household, task), headers=marta.headers)

    assert first.json() == second.json()
    assert len(listed.json()["items"]) == 1


async def test_unknown_task_is_not_found(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    response = await client.get(
        comments_url(household, {"id": "00000000-0000-0000-0000-000000000000"}),
        headers=marta.headers,
    )

    assert response.status_code == 404
    assert response.json()["error"]["code"] == "TASK_NOT_FOUND"


async def test_author_edits_and_deletes_comment(
    client: AsyncClient,
    pablo: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
) -> None:
    created = await comment(client, pablo, household, task)
    url = f"{comments_url(household, task)}/{created['id']}"

    edited = await client.patch(
        url, json={"text": "Ya compré el producto nuevo"}, headers=pablo.headers
    )
    assert edited.status_code == 200
    assert edited.json()["text"] == "Ya compré el producto nuevo"
    assert edited.json()["edited_at"] is not None

    deleted = await client.delete(url, headers=pablo.headers)
    assert deleted.status_code == 204
    listed = await client.get(comments_url(household, task), headers=pablo.headers)
    assert listed.json()["items"] == []
    again = await client.delete(url, headers=pablo.headers)
    assert again.json()["error"]["code"] == "COMMENT_NOT_FOUND"


async def test_only_the_author_changes_a_comment(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
) -> None:
    created = await comment(client, pablo, household, task)
    url = f"{comments_url(household, task)}/{created['id']}"

    edited = await client.patch(url, json={"text": "Otra cosa"}, headers=marta.headers)
    deleted = await client.delete(url, headers=marta.headers)

    assert edited.status_code == deleted.status_code == 403


async def test_admin_moderates_a_comment(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
    task: dict[str, Any],
) -> None:
    created = await comment(client, pablo, household, task)
    url = f"{comments_url(household, task)}/{created['id']}"

    forbidden = await client.post(
        f"{url}/moderation", json={"reason": "Contenido ofensivo"}, headers=pablo.headers
    )
    assert forbidden.status_code == 403

    moderated = await client.post(
        f"{url}/moderation", json={"reason": "Contenido ofensivo"}, headers=marta.headers
    )
    assert moderated.status_code == 200
    body = moderated.json()
    assert body["status"] == "moderated"
    assert body["text"] is None
    assert body["moderation"]["moderated_by"]["display_name"] == "Marta"
    assert body["moderation"]["reason"] == "Contenido ofensivo"

    listed = await client.get(comments_url(household, task), headers=pablo.headers)
    assert listed.json()["items"][0]["status"] == "moderated"
    assert listed.json()["items"][0]["text"] is None
    edited = await client.patch(url, json={"text": "Perdón"}, headers=pablo.headers)
    assert edited.status_code == 404
    events = await client.get(
        f"/households/{household['id']}/tasks/{task['id']}/events", headers=marta.headers
    )
    assert events.json()["items"][-1]["type"] == "comment_moderated"
