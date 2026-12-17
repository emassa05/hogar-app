import uuid
from datetime import timedelta

from httpx import AsyncClient

from app.common.clock import utc_now
from app.common.database import get_database
from app.modules.notifications.models import NotificationType
from app.modules.notifications.service import NotificationService
from tests.factories import RegisteredUser, create_household, join_household


async def seed_notifications(user: RegisteredUser, household_id: str, count: int) -> None:
    async with get_database().session_factory() as session:
        service = NotificationService(session)
        for index in range(count):
            await service.notify(
                [uuid.UUID(user.user_id)],
                uuid.UUID(household_id),
                NotificationType.TASK_DUE,
                f"Aviso {index}",
                "Cuerpo",
                {"task_id": str(uuid.uuid4())},
            )
        for offset, notification in enumerate(session.new):
            notification.created_at = utc_now() - timedelta(minutes=offset)
        await session.commit()


async def test_admins_receive_member_joined_notification(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> None:
    household = await create_household(client, marta)
    await join_household(client, pablo, marta, household["id"])

    response = await client.get(
        "/notifications", params={"household_id": household["id"]}, headers=marta.headers
    )

    assert response.status_code == 200
    body = response.json()
    assert body["unread_count"] == 1
    assert body["next_cursor"] is None
    [notification] = body["items"]
    assert notification["type"] == "member_joined"
    assert notification["household_id"] == household["id"]
    assert notification["title"] == "Pablo se unió al hogar"
    assert notification["data"] == {"household_id": household["id"], "user_id": pablo.user_id}
    assert notification["read_at"] is None
    pablo_inbox = await client.get("/notifications", headers=pablo.headers)
    assert pablo_inbox.json() == {"items": [], "next_cursor": None, "unread_count": 0}


async def test_inbox_paginates_newest_first(client: AsyncClient, marta: RegisteredUser) -> None:
    household = await create_household(client, marta)
    await seed_notifications(marta, household["id"], 5)

    first = await client.get("/notifications", params={"limit": 3}, headers=marta.headers)
    second = await client.get(
        "/notifications",
        params={"limit": 3, "cursor": first.json()["next_cursor"]},
        headers=marta.headers,
    )

    titles = [item["title"] for item in first.json()["items"] + second.json()["items"]]
    assert titles == [f"Aviso {index}" for index in range(5)]
    assert second.json()["next_cursor"] is None
    assert first.json()["unread_count"] == 5


async def test_mark_read_and_unread_filter(client: AsyncClient, marta: RegisteredUser) -> None:
    household = await create_household(client, marta)
    await seed_notifications(marta, household["id"], 2)
    items = (await client.get("/notifications", headers=marta.headers)).json()["items"]

    marked = await client.post(f"/notifications/{items[0]['id']}/read", headers=marta.headers)
    repeated = await client.post(f"/notifications/{items[0]['id']}/read", headers=marta.headers)
    unread = await client.get(
        "/notifications", params={"unread_only": "true"}, headers=marta.headers
    )

    assert marked.status_code == 204
    assert repeated.status_code == 204
    assert [item["id"] for item in unread.json()["items"]] == [items[1]["id"]]
    assert unread.json()["unread_count"] == 1


async def test_cannot_read_another_users_notification(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> None:
    household = await create_household(client, marta)
    await seed_notifications(marta, household["id"], 1)
    [item] = (await client.get("/notifications", headers=marta.headers)).json()["items"]

    foreign = await client.post(f"/notifications/{item['id']}/read", headers=pablo.headers)
    missing = await client.post(f"/notifications/{uuid.uuid4()}/read", headers=marta.headers)

    assert foreign.status_code == 404
    assert foreign.json()["error"]["code"] == "NOT_FOUND"
    assert missing.status_code == 404


async def test_read_all_is_scoped_to_household(client: AsyncClient, marta: RegisteredUser) -> None:
    home = await create_household(client, marta)
    other = await create_household(client, marta, name="Casa de playa")
    await seed_notifications(marta, home["id"], 2)
    await seed_notifications(marta, other["id"], 1)

    response = await client.post(
        "/notifications/read-all", params={"household_id": home["id"]}, headers=marta.headers
    )
    inbox = await client.get("/notifications", headers=marta.headers)

    assert response.status_code == 204
    assert inbox.json()["unread_count"] == 1
    assert {item["household_id"] for item in inbox.json()["items"] if item["read_at"] is None} == {
        other["id"]
    }
    await client.post("/notifications/read-all", headers=marta.headers)
    assert (await client.get("/notifications", headers=marta.headers)).json()["unread_count"] == 0


async def test_invalid_cursor_is_rejected(client: AsyncClient, marta: RegisteredUser) -> None:
    response = await client.get("/notifications", params={"cursor": "e30"}, headers=marta.headers)

    assert response.status_code == 422
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


async def test_notifications_require_authentication(client: AsyncClient) -> None:
    response = await client.get("/notifications")

    assert response.status_code == 401
