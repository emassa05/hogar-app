import uuid
from datetime import date, datetime, time
from http import HTTPStatus
from typing import Annotated

from fastapi import APIRouter, Query

from app.common.database import SessionDependency
from app.common.errors import ValidationFailedError
from app.common.idempotency import IdempotencyKeyHeader, run_idempotent
from app.common.pagination import CursorQuery, LimitQuery, decode_cursor, encode_cursor
from app.common.schemas import CursorPage
from app.modules.households.dependencies import HouseholdAccess, HouseholdContext
from app.modules.households.schemas import CatalogKey
from app.modules.routines.scheduler import RoutineScheduler
from app.modules.tasks.models import TaskStatus
from app.modules.tasks.repository import TaskCursor, TaskFilters
from app.modules.tasks.schemas import (
    AssignParticipationRequest,
    CompleteParticipationRequest,
    CreateTaskRequest,
    CreateUnplannedTaskRequest,
    TaskEventResponse,
    TaskResponse,
    UpdateTaskRequest,
)
from app.modules.tasks.task_service import TaskService

router = APIRouter(prefix="/households/{household_id}/tasks", tags=["Tareas"])
unplanned_router = APIRouter(
    prefix="/households/{household_id}/unplanned-tasks", tags=["Imprevistos"]
)

StatusQuery = Annotated[
    str | None, Query(max_length=64, description="Uno o varios separados por coma.")
]
AssigneeQuery = Annotated[
    str | None, Query(max_length=36, description="`me`, `free` o el UUID de un integrante.")
]


def parse_statuses(raw: str | None) -> frozenset[TaskStatus]:
    if raw is None:
        return frozenset()
    try:
        return frozenset(TaskStatus(value.strip()) for value in raw.split(","))
    except ValueError as error:
        raise ValidationFailedError.single(
            "query.status", "invalid_choice", "Unknown task status."
        ) from error


def parse_assignee(raw: str | None, context: HouseholdContext) -> uuid.UUID | None:
    if raw is None or raw == "free":
        return None
    if raw == "me":
        return context.user.id
    try:
        return uuid.UUID(raw)
    except ValueError as error:
        raise ValidationFailedError.single(
            "query.assignee", "invalid_format", "Expected `me`, `free` or a UUID."
        ) from error


def invalid_cursor() -> ValidationFailedError:
    return ValidationFailedError.single("query.cursor", "invalid_format", "Invalid cursor.")


def parse_task_cursor(raw: str | None) -> TaskCursor | None:
    if raw is None:
        return None
    position = decode_cursor(raw)
    try:
        return TaskCursor(
            due_date=date.fromisoformat(position["due_date"]),
            due_time=time.fromisoformat(position["due_time"]),
            task_id=uuid.UUID(position["id"]),
        )
    except (KeyError, TypeError, ValueError) as error:
        raise invalid_cursor() from error


def encode_task_cursor(cursor: TaskCursor | None) -> str | None:
    if cursor is None:
        return None
    return encode_cursor(
        {
            "due_date": cursor.due_date.isoformat(),
            "due_time": cursor.due_time.isoformat(),
            "id": str(cursor.task_id),
        }
    )


def parse_event_cursor(raw: str | None) -> tuple[datetime, uuid.UUID] | None:
    if raw is None:
        return None
    position = decode_cursor(raw)
    try:
        return datetime.fromisoformat(position["occurred_at"]), uuid.UUID(position["id"])
    except (KeyError, TypeError, ValueError) as error:
        raise invalid_cursor() from error


def encode_event_cursor(cursor: tuple[datetime, uuid.UUID] | None) -> str | None:
    if cursor is None:
        return None
    occurred_at, event_id = cursor
    return encode_cursor({"occurred_at": occurred_at.isoformat(), "id": str(event_id)})


def participation_scope(participation_id: uuid.UUID, action: str) -> str:
    return f"tasks.participations.{participation_id}.{action}"


@router.get("")
async def list_tasks(
    context: HouseholdAccess,
    session: SessionDependency,
    status: StatusQuery = None,
    assignee: AssigneeQuery = None,
    due_from: date | None = None,
    due_to: date | None = None,
    category_key: Annotated[CatalogKey | None, Query()] = None,
    routine_id: uuid.UUID | None = None,
    cursor: CursorQuery = None,
    limit: LimitQuery = 20,
) -> CursorPage[TaskResponse]:
    await RoutineScheduler(session).catch_up(context.household)
    filters = TaskFilters(
        statuses=parse_statuses(status),
        due_from=due_from,
        due_to=due_to,
        category_key=category_key,
        routine_id=routine_id,
        assignee_id=parse_assignee(assignee, context),
        only_free=assignee == "free",
    )
    items, next_cursor = await TaskService(session).page(
        context, filters, parse_task_cursor(cursor), limit
    )
    return CursorPage[TaskResponse](items=items, next_cursor=encode_task_cursor(next_cursor))


@router.post("", status_code=HTTPStatus.CREATED)
async def create_task(
    payload: CreateTaskRequest,
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
) -> TaskResponse:
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=f"households.{context.household.id}.tasks.create",
        key=idempotency_key,
        request_payload=payload.model_dump(mode="json"),
        response_model=TaskResponse,
        operation=lambda: TaskService(session).create(context, payload),
    )


@router.get("/{task_id}")
async def get_task(
    task_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> TaskResponse:
    return await TaskService(session).get(context, task_id)


@router.patch("/{task_id}")
async def update_task(
    task_id: uuid.UUID,
    payload: UpdateTaskRequest,
    context: HouseholdAccess,
    session: SessionDependency,
) -> TaskResponse:
    return await TaskService(session).update(context, task_id, payload)


@router.delete("/{task_id}", status_code=HTTPStatus.NO_CONTENT)
async def delete_task(
    task_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> None:
    await TaskService(session).delete(context, task_id)


@router.post("/{task_id}/participations/{participation_id}/take")
async def take_participation(
    task_id: uuid.UUID,
    participation_id: uuid.UUID,
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
) -> TaskResponse:
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=participation_scope(participation_id, "take"),
        key=idempotency_key,
        request_payload={},
        response_model=TaskResponse,
        operation=lambda: TaskService(session).take(context, task_id, participation_id),
    )


@router.post("/{task_id}/participations/{participation_id}/release")
async def release_participation(
    task_id: uuid.UUID,
    participation_id: uuid.UUID,
    context: HouseholdAccess,
    session: SessionDependency,
) -> TaskResponse:
    return await TaskService(session).release(context, task_id, participation_id)


@router.put("/{task_id}/participations/{participation_id}/assignee")
async def assign_participation(
    task_id: uuid.UUID,
    participation_id: uuid.UUID,
    payload: AssignParticipationRequest,
    context: HouseholdAccess,
    session: SessionDependency,
) -> TaskResponse:
    return await TaskService(session).assign(context, task_id, participation_id, payload.user_id)


@router.post("/{task_id}/participations/{participation_id}/completion")
async def complete_participation(
    task_id: uuid.UUID,
    participation_id: uuid.UUID,
    payload: CompleteParticipationRequest,
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
) -> TaskResponse:
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=participation_scope(participation_id, "complete"),
        key=idempotency_key,
        request_payload=payload.model_dump(mode="json"),
        response_model=TaskResponse,
        operation=lambda: TaskService(session).complete(
            context, task_id, participation_id, payload
        ),
    )


@router.get("/{task_id}/events")
async def list_task_events(
    task_id: uuid.UUID,
    context: HouseholdAccess,
    session: SessionDependency,
    cursor: CursorQuery = None,
    limit: LimitQuery = 20,
) -> CursorPage[TaskEventResponse]:
    items, next_cursor = await TaskService(session).events(
        context, task_id, parse_event_cursor(cursor), limit
    )
    return CursorPage[TaskEventResponse](items=items, next_cursor=encode_event_cursor(next_cursor))


@unplanned_router.post("", status_code=HTTPStatus.CREATED)
async def create_unplanned_task(
    payload: CreateUnplannedTaskRequest,
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
) -> TaskResponse:
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=f"households.{context.household.id}.unplanned_tasks.create",
        key=idempotency_key,
        request_payload=payload.model_dump(mode="json"),
        response_model=TaskResponse,
        operation=lambda: TaskService(session).create_unplanned(context, payload),
    )
