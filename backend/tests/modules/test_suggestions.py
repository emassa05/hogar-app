import asyncio
import uuid
from datetime import UTC, date, datetime
from typing import Any

import pytest
from httpx import AsyncClient, Response
from sqlalchemy import func, select, update

from app.common.database import get_database
from app.modules.households.models import Restriction
from app.modules.load import service as load_service
from app.modules.suggestions import service as suggestions_service
from app.modules.suggestions.models import Suggestion
from app.modules.tasks.models import TaskEvent, TaskEventType
from tests.factories import (
    FakeSmsSender,
    RegisteredUser,
    add_capacity,
    complete_participation_at,
    create_household,
    create_restriction,
    create_task,
    execute_statements,
    idempotency_headers,
    join_household,
    register_user,
    set_threshold,
    update_membership,
    update_task,
)

TIMEZONE = "America/Santiago"
MONDAY = date(2026, 9, 7)
WEDNESDAY = date(2026, 9, 9)
FRIDAY = "2026-09-11"
NOW = datetime(2026, 9, 9, 15, 0, tzinfo=UTC)
LONG_AGO = datetime(2026, 1, 1, tzinfo=UTC)


def freeze(monkeypatch: pytest.MonkeyPatch, now: datetime, today: date) -> None:
    monkeypatch.setattr(suggestions_service, "utc_now", lambda: now)
    monkeypatch.setattr(suggestions_service, "today_in", lambda _: today)
    monkeypatch.setattr(load_service, "today_in", lambda _: today)


@pytest.fixture(autouse=True)
def frozen_clock(monkeypatch: pytest.MonkeyPatch) -> None:
    freeze(monkeypatch, NOW, WEDNESDAY)


@pytest.fixture
async def lu(client: AsyncClient, sms: FakeSmsSender) -> RegisteredUser:
    return await register_user(client, sms, phone="+56987652222", name="Lu")


@pytest.fixture
async def household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, lu: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta, timezone=TIMEZONE)
    for user in (pablo, lu):
        joined = await join_household(client, user, marta, household["id"])
    for user in (marta, pablo, lu):
        await update_membership(household, user, joined_at=LONG_AGO)
    return {**household, "version": joined["version"]}


@pytest.fixture
async def balanced_rules(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await add_capacity(household, MONDAY, (marta, 50), (pablo, 50), (lu, 0))
    await set_threshold(client, marta, household, 10)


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
        **{
            "due_date": FRIDAY,
            "assignee_user_ids": [owner.user_id for owner in owners],
            **values,
        },
    )


async def two_tasks_for(
    client: AsyncClient, owner: RegisteredUser, household: dict[str, Any], **values: object
) -> list[dict[str, Any]]:
    return [
        await owned_task(client, owner, household, owner, title=title, **values)
        for title in ("Primera", "Segunda")
    ]


async def restrict_since_monday(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    target_type: str,
    key: str,
) -> None:
    await create_restriction(client, user, household["id"], target_type=target_type, key=key)
    await execute_statements(update(Restriction).values(starts_on=MONDAY))


async def get_page(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], **params: str | int
) -> dict[str, Any]:
    response = await client.get(
        f"/households/{household['id']}/suggestions", params=params, headers=user.headers
    )
    assert response.status_code == 200, response.text
    return dict(response.json())


async def pending(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any]
) -> list[dict[str, Any]]:
    page = await get_page(client, user, household, status="pending_agreement,pending_approval")
    return list(page["items"])


async def answer(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    suggestion: dict[str, Any],
    decision: str = "accept",
) -> Response:
    return await client.post(
        f"/households/{household['id']}/suggestions/{suggestion['id']}/agreement",
        json={"decision": decision},
        headers=user.headers,
    )


async def approve(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    suggestion: dict[str, Any],
    key: str | None = None,
) -> Response:
    return await client.post(
        f"/households/{household['id']}/suggestions/{suggestion['id']}/approval",
        headers=idempotency_headers(user, key),
    )


async def dismiss(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    suggestion: dict[str, Any],
) -> Response:
    return await client.post(
        f"/households/{household['id']}/suggestions/{suggestion['id']}/dismissal",
        headers=user.headers,
    )


async def detail(
    client: AsyncClient,
    user: RegisteredUser,
    household: dict[str, Any],
    suggestion: dict[str, Any],
) -> dict[str, Any]:
    response = await client.get(
        f"/households/{household['id']}/suggestions/{suggestion['id']}", headers=user.headers
    )
    assert response.status_code == 200, response.text
    return dict(response.json())


async def agreed_suggestion(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> dict[str, Any]:
    [suggestion] = await pending(client, marta, household)
    for user in (marta, pablo):
        response = await answer(client, user, household, suggestion)
        assert response.status_code == 200, response.text
    assert response.json()["status"] == "pending_approval"
    return dict(response.json())


async def inbox(client: AsyncClient, user: RegisteredUser, kind: str) -> list[dict[str, Any]]:
    response = await client.get("/notifications", params={"limit": 100}, headers=user.headers)
    assert response.status_code == 200, response.text
    return [item for item in response.json()["items"] if item["type"] == kind]


async def assignee_of(
    client: AsyncClient, user: RegisteredUser, household: dict[str, Any], change: dict[str, Any]
) -> str:
    response = await client.get(
        f"/households/{household['id']}/tasks/{change['task_id']}", headers=user.headers
    )
    assert response.status_code == 200, response.text
    [participation] = response.json()["participations"]
    return str(participation["assignee"]["user_id"])


def assert_not_pending(response: Response, status: str) -> None:
    assert response.status_code == 409, response.text
    assert response.json()["error"]["code"] == "SUGGESTION_NOT_PENDING"
    assert response.json()["error"]["details"] == {"status": status}


def factor_codes(suggestion: dict[str, Any]) -> set[str]:
    return {factor["code"] for factor in suggestion["justification"]["factors"]}


async def test_generation_status_follows_configuration(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)

    page = await get_page(client, pablo, household)
    assert page == {
        "items": [],
        "next_cursor": None,
        "generation_status": "capacity_not_configured",
    }

    await add_capacity(household, MONDAY, (marta, 50), (pablo, 50), (lu, 0))
    page = await get_page(client, pablo, household)
    assert page["items"] == []
    assert page["generation_status"] == "threshold_not_configured"

    await set_threshold(client, marta, household, 10)
    page = await get_page(client, pablo, household)
    assert len(page["items"]) == 1
    assert page["generation_status"] == "active"


@pytest.mark.usefixtures("balanced_rules")
async def test_household_without_load_has_no_suggestions(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    page = await get_page(client, marta, household)
    assert page == {"items": [], "next_cursor": None, "generation_status": "active"}


@pytest.mark.usefixtures("balanced_rules")
async def test_change_generates_one_explained_suggestion_and_notifies_the_involved(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    tasks = await two_tasks_for(client, marta, household)

    for user in (marta, pablo):
        assert len(await inbox(client, user, "suggestion_pending")) == 1
    assert await inbox(client, lu, "suggestion_pending") == []

    [suggestion] = await pending(client, lu, household)
    assert [suggestion] == await pending(client, marta, household)
    assert suggestion["status"] == "pending_agreement"
    assert suggestion["justification"]["summary"] == (
        "Marta supera su capacidad en 50 puntos esta semana"
    )
    assert factor_codes(suggestion) == {"over_capacity", "under_capacity"}
    [over] = [f for f in suggestion["justification"]["factors"] if f["code"] == "over_capacity"]
    assert over["member"]["user_id"] == marta.user_id
    assert over["value"] == 50
    [change] = suggestion["changes"]
    assert change["task_id"] in {task["id"] for task in tasks}
    assert change["due_date"] == FRIDAY
    assert change["from"]["user_id"] == marta.user_id
    assert change["to"]["user_id"] == pablo.user_id
    assert [agreement["decision"] for agreement in suggestion["agreements"]] == ["pending"] * 2
    assert suggestion["resolved_at"] is None
    assert suggestion["resolved_by"] is None
    assert await detail(client, lu, household, suggestion) == suggestion


@pytest.mark.usefixtures("balanced_rules")
async def test_deviation_equal_to_threshold_is_not_imbalanced(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    for owner, minutes in ((marta, 30), (marta, 30), (pablo, 40)):
        await owned_task(client, marta, household, owner, estimated_duration_minutes=minutes)
    load = await client.get(
        f"/households/{household['id']}/load",
        params={"period": "week", "date": FRIDAY},
        headers=marta.headers,
    )
    assert {member["deviation_points"] for member in load.json()["members"]} == {10, -10, 0}

    assert await pending(client, marta, household) == []


@pytest.mark.usefixtures("balanced_rules")
async def test_approval_after_both_agreements_reassigns_the_participation(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    [suggestion] = await pending(client, marta, household)
    [change] = suggestion["changes"]

    first = await answer(client, marta, household, suggestion)
    assert first.json()["status"] == "pending_agreement"
    assert_not_pending(await approve(client, marta, household, suggestion), "pending_agreement")
    second = await answer(client, pablo, household, suggestion)
    assert second.json()["status"] == "pending_approval"
    assert await assignee_of(client, marta, household, change) == marta.user_id
    assert "Sugerencia por aprobar" in {
        notice["title"] for notice in await inbox(client, marta, "suggestion_pending")
    }
    assert_not_pending(await answer(client, marta, household, suggestion), "pending_approval")

    approved = await approve(client, marta, household, suggestion)

    assert approved.status_code == 200, approved.text
    assert approved.json()["status"] == "approved"
    assert approved.json()["resolved_by"]["user_id"] == marta.user_id
    assert await assignee_of(client, marta, household, change) == pablo.user_id
    [notice] = await inbox(client, pablo, "suggestion_resolved")
    assert notice["title"] == "Sugerencia aprobada"
    assert notice["data"]["suggestion_id"] == suggestion["id"]
    assert await inbox(client, marta, "suggestion_resolved") == []
    assert await pending(client, marta, household) == []
    async with get_database().session_factory() as session:
        events = list(
            await session.scalars(select(TaskEvent).where(TaskEvent.type == TaskEventType.ASSIGNED))
        )
    assert [event.data["suggestion_id"] for event in events] == [suggestion["id"]]


@pytest.mark.usefixtures("balanced_rules")
async def test_permissions(
    client: AsyncClient,
    sms: FakeSmsSender,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    lu: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    [suggestion] = await pending(client, marta, household)

    assert (await answer(client, lu, household, suggestion)).status_code == 403
    assert (await dismiss(client, pablo, household, suggestion)).status_code == 403
    await agreed_suggestion(client, marta, pablo, household)
    assert (await approve(client, pablo, household, suggestion)).status_code == 403

    outsider = await register_user(client, sms, phone="+56987653333", name="Ana")
    path = f"/households/{household['id']}/suggestions"
    assert (await client.get(path, headers=outsider.headers)).status_code == 404
    assert (
        await client.get(f"{path}/{suggestion['id']}", headers=outsider.headers)
    ).status_code == 404
    assert (await approve(client, outsider, household, suggestion)).status_code == 404
    assert (await client.get(path)).status_code == 401

    other = await create_household(client, outsider)
    crossed = await client.get(
        f"/households/{other['id']}/suggestions/{suggestion['id']}", headers=outsider.headers
    )
    assert crossed.status_code == 404
    assert crossed.json()["error"]["code"] == "SUGGESTION_NOT_FOUND"
    assert [item["status"] for item in await pending(client, marta, household)] == [
        "pending_approval"
    ]


@pytest.mark.usefixtures("balanced_rules")
async def test_declined_change_is_rejected_and_not_proposed_again(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    [suggestion] = await pending(client, marta, household)

    declined = await answer(client, pablo, household, suggestion, "decline")

    assert declined.status_code == 200, declined.text
    assert declined.json()["status"] == "rejected"
    assert declined.json()["agreements"][1]["decision"] == "declined"
    assert await inbox(client, marta, "suggestion_resolved") == []
    assert_not_pending(await answer(client, marta, household, suggestion), "rejected")
    assert_not_pending(await dismiss(client, marta, household, suggestion), "rejected")

    [alternative] = await pending(client, marta, household)
    assert alternative["changes"][0]["task_id"] != suggestion["changes"][0]["task_id"]
    await answer(client, marta, household, alternative, "decline")
    assert await pending(client, marta, household) == []


@pytest.mark.usefixtures("balanced_rules")
async def test_admin_dismisses_a_pending_suggestion(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    suggestion = await agreed_suggestion(client, marta, pablo, household)

    dismissed = await dismiss(client, marta, household, suggestion)

    assert dismissed.status_code == 200, dismissed.text
    assert dismissed.json()["status"] == "dismissed"
    [notice] = await inbox(client, pablo, "suggestion_resolved")
    assert notice["title"] == "Sugerencia descartada"
    assert_not_pending(await dismiss(client, marta, household, suggestion), "dismissed")
    assert_not_pending(await approve(client, marta, household, suggestion), "dismissed")


@pytest.mark.usefixtures("balanced_rules")
@pytest.mark.parametrize("action", ["agreement", "approval"])
async def test_revalidation_persists_obsolescence_with_the_conflict(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
    action: str,
) -> None:
    tasks = await two_tasks_for(client, marta, household)
    [suggestion] = await pending(client, marta, household)
    if action == "approval":
        await agreed_suggestion(client, marta, pablo, household)
    [change] = suggestion["changes"]
    [task] = [task for task in tasks if task["id"] == change["task_id"]]
    await complete_participation_at(task, NOW)

    if action == "approval":
        response = await approve(client, marta, household, suggestion)
    else:
        response = await answer(client, pablo, household, suggestion)

    assert_not_pending(response, "obsolete")
    stored = await detail(client, marta, household, suggestion)
    assert stored["status"] == "obsolete"
    assert stored["resolved_at"] is not None
    assert stored["resolved_by"] is None
    assert await assignee_of(client, marta, household, change) == marta.user_id
    for user in (marta, pablo):
        [notice] = await inbox(client, user, "suggestion_resolved")
        assert notice["title"] == "Sugerencia sin efecto"


@pytest.mark.usefixtures("balanced_rules")
async def test_completing_the_task_makes_its_suggestion_obsolete(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    await two_tasks_for(client, marta, household)
    [suggestion] = await pending(client, marta, household)
    [change] = suggestion["changes"]

    completed = await client.post(
        f"/households/{household['id']}/tasks/{change['task_id']}"
        f"/participations/{change['participation_id']}/completion",
        json={},
        headers=idempotency_headers(marta),
    )

    assert completed.status_code == 200, completed.text
    assert (await detail(client, marta, household, suggestion))["status"] == "obsolete"
    [replacement] = await pending(client, marta, household)
    assert replacement["changes"][0]["task_id"] != change["task_id"]


@pytest.mark.usefixtures("balanced_rules")
async def test_new_restriction_makes_the_suggestion_obsolete(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    [suggestion] = await pending(client, marta, household)

    await restrict_since_monday(client, pablo, household, "activity", "bathroom_cleaning")

    assert await pending(client, marta, household) == []
    assert (await detail(client, marta, household, suggestion))["status"] == "obsolete"


@pytest.mark.usefixtures("balanced_rules")
async def test_never_proposes_to_restricted_unavailable_or_without_capacity(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await restrict_since_monday(client, pablo, household, "category", "cleaning")
    await two_tasks_for(client, marta, household)
    assert await pending(client, marta, household) == []

    availability = await client.put(
        f"/households/{household['id']}/members/me/availability",
        json={"slots": [{"weekday": 0, "period": "morning"}], "exceptions": []},
        headers=pablo.headers,
    )
    assert availability.status_code == 200, availability.text
    await two_tasks_for(client, marta, household, category_key="food", activity_key="cook")
    assert await pending(client, marta, household) == []


@pytest.mark.usefixtures("balanced_rules")
async def test_shared_task_is_not_proposed_to_someone_already_in_it(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await owned_task(client, marta, household, marta, pablo, kind="shared")
    alone = await two_tasks_for(client, marta, household, estimated_duration_minutes=10)

    [suggestion] = await pending(client, marta, household)
    [change] = suggestion["changes"]
    assert change["task_id"] in {task["id"] for task in alone}

    for task in alone:
        deleted = await client.delete(
            f"/households/{household['id']}/tasks/{task['id']}", headers=marta.headers
        )
        assert deleted.status_code == 204, deleted.text
    assert (await detail(client, marta, household, suggestion))["status"] == "obsolete"
    assert await pending(client, marta, household) == []


@pytest.mark.usefixtures("balanced_rules")
async def test_expired_tasks_are_not_proposed_in_the_household_time_zone(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    await two_tasks_for(client, marta, household, due_time="23:30")
    [suggestion] = await pending(client, marta, household)

    freeze(monkeypatch, datetime(2026, 9, 12, 2, 0, tzinfo=UTC), date(2026, 9, 11))
    assert [item["id"] for item in await pending(client, marta, household)] == [suggestion["id"]]

    freeze(monkeypatch, datetime(2026, 9, 12, 2, 45, tzinfo=UTC), date(2026, 9, 11))
    assert await pending(client, marta, household) == []
    assert (await detail(client, marta, household, suggestion))["status"] == "obsolete"


@pytest.mark.usefixtures("balanced_rules")
async def test_pending_swap_blocks_the_suggestion(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
) -> None:
    tasks = await two_tasks_for(client, marta, household)
    for task in tasks:
        response = await client.post(
            f"/households/{household['id']}/swap-requests",
            json={
                "type": "handover",
                "offered_participation_id": task["participations"][0]["id"],
            },
            headers=idempotency_headers(marta),
        )
        assert response.status_code == 201, response.text

    page = await get_page(client, marta, household)
    assert page["items"]
    assert {item["status"] for item in page["items"]} == {"obsolete"}


@pytest.mark.usefixtures("balanced_rules")
async def test_same_idempotency_key_replays_the_approval(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    suggestion = await agreed_suggestion(client, marta, pablo, household)
    key = str(uuid.uuid4())

    first = await approve(client, marta, household, suggestion, key)
    replay = await approve(client, marta, household, suggestion, key)

    assert first.status_code == replay.status_code == 200, replay.text
    assert first.json() == replay.json()
    assert len(await inbox(client, pablo, "suggestion_resolved")) == 1
    assert_not_pending(await approve(client, marta, household, suggestion), "approved")


@pytest.mark.usefixtures("balanced_rules")
async def test_concurrent_approvals_apply_once(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    suggestion = await agreed_suggestion(client, marta, pablo, household)

    responses = await asyncio.wait_for(
        asyncio.gather(*(approve(client, marta, household, suggestion) for _ in range(5))),
        timeout=20,
    )

    assert sorted(response.status_code for response in responses) == [200, 409, 409, 409, 409]
    async with get_database().session_factory() as session:
        events = await session.scalar(
            select(func.count())
            .select_from(TaskEvent)
            .where(TaskEvent.type == TaskEventType.ASSIGNED)
        )
    assert events == 1
    assert len(await inbox(client, pablo, "suggestion_resolved")) == 1


@pytest.mark.usefixtures("balanced_rules")
async def test_concurrent_approval_and_completion_never_deadlock(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    suggestion = await agreed_suggestion(client, marta, pablo, household)
    [change] = suggestion["changes"]

    approval, completion, listed = await asyncio.wait_for(
        asyncio.gather(
            approve(client, marta, household, suggestion),
            client.post(
                f"/households/{household['id']}/tasks/{change['task_id']}"
                f"/participations/{change['participation_id']}/completion",
                json={},
                headers=idempotency_headers(marta),
            ),
            get_page(client, pablo, household),
        ),
        timeout=20,
    )

    assert listed["generation_status"] == "active"
    if approval.status_code == 200:
        assert completion.status_code == 403
        assert await assignee_of(client, marta, household, change) == pablo.user_id
    else:
        assert approval.status_code == 409
        assert completion.status_code == 200
        assert await assignee_of(client, marta, household, change) == marta.user_id


@pytest.mark.usefixtures("balanced_rules")
async def test_concurrent_reads_do_not_duplicate_suggestions(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    tasks = await two_tasks_for(client, marta, household)
    async with get_database().session_factory() as session:
        await session.delete((await session.scalars(select(Suggestion))).one())
        await session.commit()
    assert tasks

    pages = await asyncio.gather(*(get_page(client, marta, household) for _ in range(5)))

    assert len({page["items"][0]["id"] for page in pages}) == 1
    assert all(len(page["items"]) == 1 for page in pages)


@pytest.mark.usefixtures("balanced_rules")
async def test_next_week_load_is_evaluated_when_it_arrives(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    for task in await two_tasks_for(client, marta, household):
        await update_task(task, due_date=date(2026, 9, 15))
    page = await get_page(client, marta, household)
    assert [item["status"] for item in page["items"]] == ["obsolete"]

    freeze(monkeypatch, datetime(2026, 9, 14, 15, 0, tzinfo=UTC), date(2026, 9, 14))
    assert len(await pending(client, marta, household)) == 1


@pytest.mark.usefixtures("balanced_rules")
async def test_pagination_filters_and_invalid_parameters(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
) -> None:
    await two_tasks_for(client, marta, household)
    [first] = await pending(client, marta, household)
    await dismiss(client, marta, household, first)

    whole = await get_page(client, marta, household)
    assert len(whole["items"]) == 2
    page = await get_page(client, marta, household, limit=1)
    rest = await get_page(client, marta, household, limit=1, cursor=page["next_cursor"])
    assert page["items"] + rest["items"] == whole["items"]
    assert rest["next_cursor"] is None

    filtered = await get_page(client, marta, household, status="dismissed")
    assert [item["id"] for item in filtered["items"]] == [first["id"]]

    path = f"/households/{household['id']}/suggestions"
    for params in ({"status": "unknown"}, {"status": ""}, {"cursor": "e30"}, {"limit": "0"}):
        response = await client.get(path, params=params, headers=marta.headers)
        assert response.status_code == 422, response.text


@pytest.mark.usefixtures("balanced_rules")
async def test_preferences_availability_and_history_support_the_choice(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    household: dict[str, Any],
) -> None:
    profile = f"/households/{household['id']}/members/me"
    for section, payload in (
        ("preferences", {"preferred_activity_keys": ["cook"]}),
        ("availability", {"slots": [{"weekday": 4, "period": "evening"}], "exceptions": []}),
    ):
        saved = await client.put(f"{profile}/{section}", json=payload, headers=pablo.headers)
        assert saved.status_code == 200, saved.text
    for owner in (marta, pablo):
        past = await owned_task(
            client,
            marta,
            household,
            owner,
            due_date="2026-08-28",
            category_key="food",
            activity_key="cook",
            estimated_duration_minutes=60 if owner is marta else 20,
        )
        await complete_participation_at(past, datetime(2026, 8, 28, 15, 0, tzinfo=UTC))
    await owned_task(client, marta, household, marta)
    cooking = await owned_task(
        client, marta, household, marta, category_key="food", activity_key="cook"
    )

    [current] = await pending(client, marta, household)
    if current["changes"][0]["task_id"] != cooking["id"]:
        await dismiss(client, marta, household, current)
        [current] = await pending(client, marta, household)

    assert current["changes"][0]["task_id"] == cooking["id"]
    assert factor_codes(current) == {
        "over_capacity",
        "under_capacity",
        "availability_match",
        "preference_match",
        "recent_history",
        "accumulated_load",
    }
