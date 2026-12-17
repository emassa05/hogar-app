import uuid
from typing import Any

import pytest
from httpx import AsyncClient

from tests.factories import (
    RegisteredUser,
    create_household,
    create_restriction,
    create_task,
    idempotency_headers,
    join_household,
    task_payload,
)


def tasks_url(household: dict[str, Any]) -> str:
    return f"/households/{household['id']}/tasks"


def participation_url(household: dict[str, Any], task: dict[str, Any], index: int = 0) -> str:
    participation_id = task["participations"][index]["id"]
    return f"{tasks_url(household)}/{task['id']}/participations/{participation_id}"


@pytest.fixture
async def household(client: AsyncClient, marta: RegisteredUser) -> dict[str, Any]:
    return await create_household(client, marta)


@pytest.fixture
async def shared_household(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser
) -> dict[str, Any]:
    household = await create_household(client, marta)
    await join_household(client, pablo, marta, household["id"])
    return household


async def test_create_individual_task_assigned_to_self(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    response = await client.post(
        tasks_url(household),
        json=task_payload(
            description="  Usar el producto sin lejía  ", assignee_user_ids=[marta.user_id]
        ),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 201, response.text
    body = response.json()
    assert body["title"] == "Fregar el baño"
    assert body["description"] == "Usar el producto sin lejía"
    assert body["category_name"] == "Limpieza"
    assert body["activity_name"] == "Limpiar el baño"
    assert body["due_time"] == "20:00"
    assert body["priority"] == "medium"
    assert body["status"] == "pending"
    assert body["origin"] == "manual"
    assert body["load_share"] == 1
    assert body["reference_duration_minutes"] is None
    assert body["routine_id"] is None
    assert body["performed_on"] is None
    assert body["completed_at"] is None
    assert body["version"] == 1
    assert body["created_by"]["user_id"] == marta.user_id
    [participation] = body["participations"]
    assert participation["assignee"]["user_id"] == marta.user_id
    assert participation["assignee"]["display_name"] == "Marta"
    assert participation["status"] == "pending"
    fetched = await client.get(f"{tasks_url(household)}/{body['id']}", headers=marta.headers)
    assert fetched.json() == body


async def test_create_shared_task_leaves_remaining_participations_free(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(
        client,
        marta,
        household["id"],
        kind="shared",
        participant_count=3,
        assignee_user_ids=[marta.user_id],
        due_time=None,
    )

    assert task["kind"] == "shared"
    assert task["due_time"] is None
    assert task["load_share"] == pytest.approx(1 / 3)
    assert [p["assignee"] is None for p in task["participations"]] == [False, True, True]


async def test_shared_task_defaults_to_two_participations(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"], kind="shared")

    assert len(task["participations"]) == 2


@pytest.mark.parametrize(
    ("overrides", "field", "code"),
    [
        ({"kind": "shared", "participant_count": 1}, "body", "out_of_range"),
        ({"kind": "individual", "participant_count": 2}, "body", "conflicting_values"),
        ({"participant_count": 11, "kind": "shared"}, "body.participant_count", "out_of_range"),
        ({"title": "   "}, "body.title", "too_short"),
        ({"effort": 6}, "body.effort", "out_of_range"),
        ({"estimated_duration_minutes": 0}, "body.estimated_duration_minutes", "out_of_range"),
        ({"category_key": "space"}, "body.category_key", "unknown_key"),
        ({"activity_key": "walk_on_moon"}, "body.activity_key", "unknown_key"),
        ({"activity_key": "cook"}, "body.activity_key", "conflicting_values"),
        ({"due_time": "25:00"}, "body.due_time", "invalid_format"),
    ],
)
async def test_create_task_validation(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    overrides: dict[str, Any],
    field: str,
    code: str,
) -> None:
    response = await client.post(
        tasks_url(household), json=task_payload(**overrides), headers=idempotency_headers(marta)
    )

    assert response.status_code == 422, response.text
    assert {"field": field, "code": code} in [
        {"field": error["field"], "code": error["code"]}
        for error in response.json()["error"]["details"]["fields"]
    ]


async def test_create_task_rejects_duplicated_and_excess_assignees(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    duplicated = await client.post(
        tasks_url(household),
        json=task_payload(kind="shared", assignee_user_ids=[marta.user_id, marta.user_id]),
        headers=idempotency_headers(marta),
    )
    excess = await client.post(
        tasks_url(household),
        json=task_payload(assignee_user_ids=[marta.user_id, str(uuid.uuid4())]),
        headers=idempotency_headers(marta),
    )

    assert duplicated.status_code == 422
    assert duplicated.json()["error"]["details"]["fields"][0]["code"] == "duplicated"
    assert excess.status_code == 422
    assert excess.json()["error"]["details"]["fields"][0]["code"] == "out_of_range"


async def test_member_cannot_assign_task_to_someone_else(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    response = await client.post(
        tasks_url(shared_household),
        json=task_payload(assignee_user_ids=[marta.user_id]),
        headers=idempotency_headers(pablo),
    )

    assert response.status_code == 403
    assert response.json()["error"]["code"] == "ADMIN_REQUIRED"


async def test_admin_assigns_task_to_another_member(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    task = await create_task(
        client, marta, shared_household["id"], assignee_user_ids=[pablo.user_id]
    )

    assert task["participations"][0]["assignee"]["user_id"] == pablo.user_id


async def test_create_task_for_non_member_is_not_found(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    response = await client.post(
        tasks_url(household),
        json=task_payload(assignee_user_ids=[pablo.user_id]),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 404
    assert response.json()["error"]["code"] == "MEMBER_NOT_FOUND"


@pytest.mark.parametrize(
    ("target_type", "key"), [("category", "cleaning"), ("activity", "bathroom_cleaning")]
)
async def test_create_task_for_restricted_assignee_conflicts(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    target_type: str,
    key: str,
) -> None:
    restriction = await create_restriction(client, marta, household["id"], target_type, key)

    response = await client.post(
        tasks_url(household),
        json=task_payload(assignee_user_ids=[marta.user_id]),
        headers=idempotency_headers(marta),
    )

    assert response.status_code == 409
    assert response.json()["error"]["code"] == "ASSIGNEE_RESTRICTED"
    assert response.json()["error"]["details"] == {
        "user_id": marta.user_id,
        "restriction_id": restriction["id"],
    }


async def test_create_task_replays_idempotent_request(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    headers = idempotency_headers(marta)

    first = await client.post(tasks_url(household), json=task_payload(), headers=headers)
    second = await client.post(tasks_url(household), json=task_payload(), headers=headers)
    listed = await client.get(tasks_url(household), headers=marta.headers)

    assert second.status_code == 201
    assert second.json() == first.json()
    assert len(listed.json()["items"]) == 1


async def test_tasks_are_isolated_between_households(
    client: AsyncClient, marta: RegisteredUser, pablo: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])
    other = await create_household(client, pablo)

    outsider = await client.get(f"{tasks_url(household)}/{task['id']}", headers=pablo.headers)
    wrong_household = await client.get(f"{tasks_url(other)}/{task['id']}", headers=pablo.headers)

    assert outsider.status_code == 404
    assert outsider.json()["error"]["code"] == "HOUSEHOLD_NOT_FOUND"
    assert wrong_household.status_code == 404
    assert wrong_household.json()["error"]["code"] == "TASK_NOT_FOUND"


async def test_list_tasks_orders_by_due_and_computes_overdue(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    end_of_day = await create_task(client, marta, household["id"], title="C", due_time=None)
    evening = await create_task(client, marta, household["id"], title="B", due_time="20:00")
    overdue = await create_task(client, marta, household["id"], title="A", due_date="2020-01-01")

    response = await client.get(tasks_url(household), headers=marta.headers)
    only_overdue = await client.get(
        tasks_url(household), params={"status": "overdue"}, headers=marta.headers
    )
    pending = await client.get(
        tasks_url(household), params={"status": "pending,completed"}, headers=marta.headers
    )

    assert response.status_code == 200
    assert [task["id"] for task in response.json()["items"]] == [
        overdue["id"],
        evening["id"],
        end_of_day["id"],
    ]
    assert response.json()["next_cursor"] is None
    assert overdue["status"] == "overdue"
    assert overdue["participations"][0]["status"] == "overdue"
    assert [task["id"] for task in only_overdue.json()["items"]] == [overdue["id"]]
    assert [task["id"] for task in pending.json()["items"]] == [evening["id"], end_of_day["id"]]


async def test_list_tasks_paginates_with_cursor(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    created = [
        await create_task(client, marta, household["id"], due_date=f"2099-01-0{day}")
        for day in (1, 2, 3)
    ]

    first = await client.get(tasks_url(household), params={"limit": 2}, headers=marta.headers)
    second = await client.get(
        tasks_url(household),
        params={"limit": 2, "cursor": first.json()["next_cursor"]},
        headers=marta.headers,
    )

    assert [task["id"] for task in first.json()["items"]] == [t["id"] for t in created[:2]]
    assert [task["id"] for task in second.json()["items"]] == [created[2]["id"]]
    assert second.json()["next_cursor"] is None


async def test_list_tasks_filters_by_assignee_and_category(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    mine = await create_task(
        client, marta, shared_household["id"], assignee_user_ids=[marta.user_id]
    )
    pablos = await create_task(
        client,
        marta,
        shared_household["id"],
        assignee_user_ids=[pablo.user_id],
        category_key="food",
        activity_key="cook",
    )
    free = await create_task(client, marta, shared_household["id"])

    async def ids(**params: str) -> list[str]:
        response = await client.get(
            tasks_url(shared_household), params=params, headers=marta.headers
        )
        assert response.status_code == 200, response.text
        return [task["id"] for task in response.json()["items"]]

    assert await ids(assignee="me") == [mine["id"]]
    assert await ids(assignee=pablo.user_id) == [pablos["id"]]
    assert await ids(assignee="free") == [free["id"]]
    assert await ids(category_key="food") == [pablos["id"]]


@pytest.mark.parametrize(
    ("params", "field"),
    [
        ({"status": "doing"}, "query.status"),
        ({"assignee": "someone"}, "query.assignee"),
        ({"cursor": "bm90LWpzb24"}, "query.cursor"),
    ],
)
async def test_list_tasks_rejects_invalid_query(
    client: AsyncClient,
    marta: RegisteredUser,
    household: dict[str, Any],
    params: dict[str, str],
    field: str,
) -> None:
    response = await client.get(tasks_url(household), params=params, headers=marta.headers)

    assert response.status_code == 422
    assert response.json()["error"]["details"]["fields"][0]["field"] == field


async def test_update_task_bumps_version_and_records_changes(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])

    response = await client.patch(
        f"{tasks_url(household)}/{task['id']}",
        json={"version": 1, "due_date": "2099-10-07", "priority": "high", "due_time": None},
        headers=marta.headers,
    )
    events = await client.get(f"{tasks_url(household)}/{task['id']}/events", headers=marta.headers)

    assert response.status_code == 200, response.text
    assert response.json()["version"] == 2
    assert response.json()["due_date"] == "2099-10-07"
    assert response.json()["due_time"] is None
    assert response.json()["priority"] == "high"
    assert [event["type"] for event in events.json()["items"]] == ["created", "updated"]
    assert events.json()["items"][1]["data"] == {
        "changes": {
            "due_date": ["2099-10-06", "2099-10-07"],
            "due_time": ["20:00", None],
            "priority": ["medium", "high"],
        }
    }
    assert events.json()["items"][1]["actor"]["user_id"] == marta.user_id


async def test_update_task_with_stale_version_fails(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])
    url = f"{tasks_url(household)}/{task['id']}"
    await client.patch(url, json={"version": 1, "title": "Primero"}, headers=marta.headers)

    response = await client.patch(url, json={"version": 1, "title": "Tarde"}, headers=marta.headers)

    assert response.status_code == 412
    assert response.json()["error"]["details"] == {"current_version": 2}


@pytest.mark.parametrize(
    "payload",
    [{"version": 1}, {"version": 1, "title": None}, {"version": 1, "kind": "shared"}],
)
async def test_update_task_validation(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any], payload: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])

    response = await client.patch(
        f"{tasks_url(household)}/{task['id']}", json=payload, headers=marta.headers
    )

    assert response.status_code == 422


async def test_update_category_must_match_activity(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])
    url = f"{tasks_url(household)}/{task['id']}"

    mismatched = await client.patch(
        url, json={"version": 1, "category_key": "food"}, headers=marta.headers
    )
    matched = await client.patch(
        url,
        json={"version": 1, "category_key": "food", "activity_key": "cook"},
        headers=marta.headers,
    )

    assert mismatched.status_code == 422
    assert matched.status_code == 200
    assert matched.json()["activity_name"] == "Cocinar"


async def test_update_category_conflicts_with_assignee_restriction(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"], assignee_user_ids=[marta.user_id])
    await create_restriction(client, marta, household["id"], "category", "food")

    response = await client.patch(
        f"{tasks_url(household)}/{task['id']}",
        json={"version": 1, "category_key": "food", "activity_key": "cook"},
        headers=marta.headers,
    )

    assert response.status_code == 409
    assert response.json()["error"]["code"] == "ASSIGNEE_RESTRICTED"


async def test_delete_task_hides_it(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])
    url = f"{tasks_url(household)}/{task['id']}"

    deleted = await client.delete(url, headers=marta.headers)
    fetched = await client.get(url, headers=marta.headers)
    listed = await client.get(tasks_url(household), headers=marta.headers)
    deleted_again = await client.delete(url, headers=marta.headers)

    assert deleted.status_code == 204
    assert fetched.status_code == 404
    assert fetched.json()["error"]["code"] == "TASK_NOT_FOUND"
    assert listed.json()["items"] == []
    assert deleted_again.status_code == 404


async def test_take_and_release_free_participation(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    task = await create_task(client, marta, shared_household["id"])
    url = participation_url(shared_household, task)

    taken = await client.post(f"{url}/take", headers=idempotency_headers(pablo))
    taken_again = await client.post(f"{url}/take", headers=idempotency_headers(marta))
    released_by_other = await client.post(f"{url}/release", headers=marta.headers)
    released = await client.post(f"{url}/release", headers=pablo.headers)
    events = await client.get(
        f"{tasks_url(shared_household)}/{task['id']}/events", headers=marta.headers
    )

    assert taken.status_code == 200, taken.text
    assert taken.json()["participations"][0]["assignee"]["user_id"] == pablo.user_id
    assert taken.json()["version"] == 2
    assert taken_again.status_code == 409
    assert taken_again.json()["error"]["code"] == "PARTICIPATION_NOT_AVAILABLE"
    assert released_by_other.status_code == 403
    assert released_by_other.json()["error"]["code"] == "PARTICIPATION_NOT_OWNED"
    assert released.status_code == 200
    assert released.json()["participations"][0]["assignee"] is None
    assert [event["type"] for event in events.json()["items"]] == [
        "created",
        "taken",
        "released",
    ]


async def test_cannot_take_two_participations_of_same_task(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(
        client, marta, household["id"], kind="shared", assignee_user_ids=[marta.user_id]
    )

    response = await client.post(
        f"{participation_url(household, task, 1)}/take", headers=idempotency_headers(marta)
    )

    assert response.status_code == 409
    assert response.json()["error"]["code"] == "CONFLICT"


async def test_restricted_member_cannot_take_task(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])
    await create_restriction(client, marta, household["id"], "activity", "bathroom_cleaning")

    response = await client.post(
        f"{participation_url(household, task)}/take", headers=idempotency_headers(marta)
    )

    assert response.status_code == 409
    assert response.json()["error"]["code"] == "ASSIGNEE_RESTRICTED"


async def test_admin_assigns_and_unassigns_participation(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    task = await create_task(client, marta, shared_household["id"])
    url = f"{participation_url(shared_household, task)}/assignee"

    by_member = await client.put(url, json={"user_id": marta.user_id}, headers=pablo.headers)
    assigned = await client.put(url, json={"user_id": pablo.user_id}, headers=marta.headers)
    unassigned = await client.put(url, json={"user_id": None}, headers=marta.headers)
    stranger = await client.put(url, json={"user_id": str(uuid.uuid4())}, headers=marta.headers)
    events = await client.get(
        f"{tasks_url(shared_household)}/{task['id']}/events", headers=marta.headers
    )

    assert by_member.status_code == 403
    assert by_member.json()["error"]["code"] == "ADMIN_REQUIRED"
    assert assigned.status_code == 200
    assert assigned.json()["participations"][0]["assignee"]["user_id"] == pablo.user_id
    assert unassigned.json()["participations"][0]["assignee"] is None
    assert stranger.status_code == 404
    assert stranger.json()["error"]["code"] == "MEMBER_NOT_FOUND"
    assert events.json()["items"][1]["data"] == {
        "participation_id": task["participations"][0]["id"],
        "from_user_id": None,
        "to_user_id": pablo.user_id,
    }


async def test_complete_shared_task_after_every_participation(
    client: AsyncClient,
    marta: RegisteredUser,
    pablo: RegisteredUser,
    shared_household: dict[str, Any],
) -> None:
    task = await create_task(
        client,
        marta,
        shared_household["id"],
        kind="shared",
        assignee_user_ids=[marta.user_id, pablo.user_id],
    )
    martas = f"{participation_url(shared_household, task, 0)}/completion"
    pablos = f"{participation_url(shared_household, task, 1)}/completion"

    by_admin_for_other = await client.post(pablos, json={}, headers=idempotency_headers(marta))
    first = await client.post(
        martas, json={"actual_duration_minutes": 30}, headers=idempotency_headers(marta)
    )
    second = await client.post(
        pablos, json={"actual_duration_minutes": 40}, headers=idempotency_headers(pablo)
    )
    again = await client.post(martas, json={}, headers=idempotency_headers(marta))

    assert by_admin_for_other.status_code == 403
    assert by_admin_for_other.json()["error"]["code"] == "PARTICIPATION_NOT_OWNED"
    assert first.status_code == 200, first.text
    assert first.json()["status"] == "pending"
    assert first.json()["participations"][0]["status"] == "completed"
    assert first.json()["reference_duration_minutes"] == 30
    assert second.json()["status"] == "completed"
    assert second.json()["completed_at"] is not None
    assert second.json()["reference_duration_minutes"] == 35
    assert again.status_code == 409
    assert again.json()["error"]["code"] == "PARTICIPATION_NOT_AVAILABLE"


async def test_completion_is_idempotent_and_locks_task(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"], assignee_user_ids=[marta.user_id])
    url = f"{participation_url(household, task)}/completion"
    headers = idempotency_headers(marta)

    first = await client.post(url, json={"actual_duration_minutes": 25}, headers=headers)
    replay = await client.post(url, json={"actual_duration_minutes": 25}, headers=headers)
    reused = await client.post(url, json={"actual_duration_minutes": 26}, headers=headers)
    edit = await client.patch(
        f"{tasks_url(household)}/{task['id']}",
        json={"version": first.json()["version"], "title": "Otra"},
        headers=marta.headers,
    )
    release = await client.post(
        f"{participation_url(household, task)}/release", headers=marta.headers
    )
    completed = await client.get(
        tasks_url(household), params={"status": "completed"}, headers=marta.headers
    )

    assert first.json()["status"] == "completed"
    assert replay.json() == first.json()
    assert reused.status_code == 409
    assert reused.json()["error"]["code"] == "IDEMPOTENCY_KEY_REUSED"
    assert edit.status_code == 409
    assert edit.json()["error"]["code"] == "TASK_COMPLETED_LOCKED"
    assert release.status_code == 409
    assert [item["id"] for item in completed.json()["items"]] == [task["id"]]


async def test_unknown_participation_is_not_found(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])

    response = await client.post(
        f"{tasks_url(household)}/{task['id']}/participations/{uuid.uuid4()}/release",
        headers=marta.headers,
    )

    assert response.status_code == 404
    assert response.json()["error"]["code"] == "NOT_FOUND"


async def test_task_events_paginate_oldest_first(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    task = await create_task(client, marta, household["id"])
    url = f"{tasks_url(household)}/{task['id']}"
    for version, title in enumerate(["Uno", "Dos"], start=1):
        await client.patch(url, json={"version": version, "title": title}, headers=marta.headers)

    first = await client.get(f"{url}/events", params={"limit": 2}, headers=marta.headers)
    second = await client.get(
        f"{url}/events",
        params={"limit": 2, "cursor": first.json()["next_cursor"]},
        headers=marta.headers,
    )

    assert [event["type"] for event in first.json()["items"]] == ["created", "updated"]
    assert [event["data"]["changes"]["title"][1] for event in second.json()["items"]] == ["Dos"]
    assert second.json()["next_cursor"] is None


async def test_list_tasks_filters_by_due_range(
    client: AsyncClient, marta: RegisteredUser, household: dict[str, Any]
) -> None:
    created = [
        await create_task(client, marta, household["id"], due_date=f"2099-01-0{day}")
        for day in (1, 2, 3)
    ]

    response = await client.get(
        tasks_url(household),
        params={"due_from": "2099-01-02", "due_to": "2099-01-02"},
        headers=marta.headers,
    )

    assert [task["id"] for task in response.json()["items"]] == [created[1]["id"]]
