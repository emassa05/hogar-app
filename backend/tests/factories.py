import re
import uuid
from dataclasses import dataclass, field
from datetime import date, datetime
from typing import Any

from httpx import AsyncClient
from sqlalchemy import Executable, update

from app.common.clock import utc_now
from app.common.database import get_database
from app.modules.households.capacity_models import CapacityDistribution
from app.modules.households.models import Household, Membership
from app.modules.tasks.models import Participation, Task

DEFAULT_PASSWORD = "Equilibrio1"
_CODE_PATTERN = re.compile(r"(\d{3}) (\d{3})")


@dataclass
class FakeSmsSender:
    messages: list[tuple[str, str]] = field(default_factory=list)

    async def send(self, to: str, body: str) -> None:
        self.messages.append((to, body))

    def last_code_for(self, phone: str) -> str:
        for recipient, body in reversed(self.messages):
            if recipient == phone:
                match = _CODE_PATTERN.search(body)
                if match:
                    return match.group(1) + match.group(2)
        raise AssertionError(f"No SMS sent to {phone}")


@dataclass
class RegisteredUser:
    phone: str
    password: str
    body: dict[str, Any]

    @property
    def access_token(self) -> str:
        return str(self.body["tokens"]["access_token"])

    @property
    def refresh_token(self) -> str:
        return str(self.body["tokens"]["refresh_token"])

    @property
    def user_id(self) -> str:
        return str(self.body["user"]["id"])

    @property
    def headers(self) -> dict[str, str]:
        return {"Authorization": f"Bearer {self.access_token}"}


async def verify_phone(
    client: AsyncClient, sms: FakeSmsSender, phone: str, purpose: str = "registration"
) -> str:
    requested = await client.post(
        "/auth/phone-verifications", json={"phone": phone, "purpose": purpose}
    )
    assert requested.status_code == 202, requested.text
    verification_id = requested.json()["verification_id"]
    confirmed = await client.post(
        f"/auth/phone-verifications/{verification_id}/confirm",
        json={"code": sms.last_code_for(phone)},
    )
    assert confirmed.status_code == 200, confirmed.text
    return str(confirmed.json()["verification_token"])


async def register_user(
    client: AsyncClient,
    sms: FakeSmsSender,
    phone: str = "+56987654321",
    name: str = "Marta",
    password: str = DEFAULT_PASSWORD,
) -> RegisteredUser:
    token = await verify_phone(client, sms, phone)
    response = await client.post(
        "/auth/register",
        json={"verification_token": token, "password": password, "name": name, "avatar": "indigo"},
    )
    assert response.status_code == 201, response.text
    return RegisteredUser(phone=phone, password=password, body=response.json())


def idempotency_headers(user: RegisteredUser, key: str | None = None) -> dict[str, str]:
    return {**user.headers, "Idempotency-Key": key or str(uuid.uuid4())}


async def create_household(
    client: AsyncClient,
    user: RegisteredUser,
    name: str = "Casa Los Robles",
    timezone: str = "America/Santiago",
) -> dict[str, Any]:
    response = await client.post(
        "/households",
        json={"name": name, "timezone": timezone},
        headers=idempotency_headers(user),
    )
    assert response.status_code == 201, response.text
    return dict(response.json())


async def get_invitation_code(client: AsyncClient, admin: RegisteredUser, household_id: str) -> str:
    response = await client.get(f"/households/{household_id}/invitation", headers=admin.headers)
    assert response.status_code == 200, response.text
    return str(response.json()["code"])


async def join_household(
    client: AsyncClient, user: RegisteredUser, admin: RegisteredUser, household_id: str
) -> dict[str, Any]:
    code = await get_invitation_code(client, admin, household_id)
    response = await client.post(f"/invitations/{code}/accept", headers=user.headers)
    assert response.status_code == 201, response.text
    return dict(response.json())


async def create_restriction(
    client: AsyncClient,
    user: RegisteredUser,
    household_id: str,
    target_type: str = "activity",
    key: str = "cook",
    **values: object,
) -> dict[str, Any]:
    response = await client.post(
        f"/households/{household_id}/members/me/restrictions",
        json={"target": {"type": target_type, "key": key}, "kind": "permanent", **values},
        headers=user.headers,
    )
    assert response.status_code == 201, response.text
    return dict(response.json())


def task_payload(**overrides: object) -> dict[str, Any]:
    return {
        "title": "Fregar el baño",
        "category_key": "cleaning",
        "activity_key": "bathroom_cleaning",
        "due_date": "2099-10-06",
        "due_time": "20:00",
        "estimated_duration_minutes": 30,
        "effort": 3,
        "mental_load": 2,
        "kind": "individual",
        **overrides,
    }


async def create_task(
    client: AsyncClient, user: RegisteredUser, household_id: str, **overrides: object
) -> dict[str, Any]:
    response = await client.post(
        f"/households/{household_id}/tasks",
        json=task_payload(**overrides),
        headers=idempotency_headers(user),
    )
    assert response.status_code == 201, response.text
    return dict(response.json())


async def execute_statements(*statements: Executable) -> None:
    async with get_database().session_factory() as session:
        for statement in statements:
            await session.execute(statement)
        await session.commit()


async def update_task(task: dict[str, Any], **values: object) -> None:
    await execute_statements(update(Task).where(Task.id == uuid.UUID(task["id"])).values(**values))


async def complete_participation_at(
    task: dict[str, Any],
    completed_at: datetime,
    index: int = 0,
    actual_minutes: int | None = None,
    *,
    finishes_task: bool = True,
) -> None:
    participation_id = uuid.UUID(task["participations"][index]["id"])
    await execute_statements(
        update(Participation)
        .where(Participation.id == participation_id)
        .values(completed_at=completed_at, actual_duration_minutes=actual_minutes)
    )
    if finishes_task:
        await update_task(task, completed_at=completed_at)


async def update_membership(
    household: dict[str, Any], user: RegisteredUser, **values: object
) -> None:
    await execute_statements(
        update(Membership)
        .where(
            Membership.household_id == uuid.UUID(household["id"]),
            Membership.user_id == uuid.UUID(user.user_id),
        )
        .values(**values)
    )


async def add_capacity(
    household: dict[str, Any],
    effective_from: date,
    *shares: tuple[RegisteredUser, int],
    membership_version: int | None = None,
) -> None:
    household_id = uuid.UUID(household["id"])
    references = {
        user.user_id: {
            "user_id": user.user_id,
            "display_name": str(user.body["user"]["name"]),
            "avatar": None,
            "is_active": True,
        }
        for user, _ in shares
    }
    async with get_database().session_factory() as session:
        stored = await session.get_one(Household, household_id)
        session.add(
            CapacityDistribution(
                household_id=household_id,
                membership_version=(
                    stored.capacity_membership_version
                    if membership_version is None
                    else membership_version
                ),
                effective_from=effective_from,
                approved_at=utc_now(),
                approved_by=references[shares[0][0].user_id],
                allocations=[
                    {"member": references[user.user_id], "percent": percent}
                    for user, percent in shares
                ],
            )
        )
        await session.commit()


async def set_threshold(
    client: AsyncClient, admin: RegisteredUser, household: dict[str, Any], threshold: int
) -> None:
    response = await client.patch(
        f"/households/{household['id']}",
        json={"version": household["version"], "imbalance_threshold_percent": threshold},
        headers=admin.headers,
    )
    assert response.status_code == 200, response.text
