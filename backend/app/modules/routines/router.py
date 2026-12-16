import uuid
from datetime import datetime
from http import HTTPStatus

from fastapi import APIRouter

from app.common.database import SessionDependency
from app.common.errors import ValidationFailedError
from app.common.idempotency import IdempotencyKeyHeader, run_idempotent
from app.common.pagination import CursorQuery, LimitQuery, decode_cursor, encode_cursor
from app.common.schemas import CursorPage
from app.modules.households.dependencies import HouseholdAccess
from app.modules.routines.routine_service import RoutineService
from app.modules.routines.scheduler import RoutineScheduler
from app.modules.routines.schemas import (
    CreateRoutineRequest,
    RoutineResponse,
    UpdateRoutineRequest,
)

router = APIRouter(prefix="/households/{household_id}/routines", tags=["Rutinas"])


def parse_routine_cursor(raw: str | None) -> tuple[datetime, uuid.UUID] | None:
    if raw is None:
        return None
    position = decode_cursor(raw)
    try:
        return datetime.fromisoformat(position["created_at"]), uuid.UUID(position["id"])
    except (KeyError, TypeError, ValueError) as error:
        raise ValidationFailedError.single(
            "query.cursor", "invalid_format", "Invalid cursor."
        ) from error


def encode_routine_cursor(cursor: tuple[datetime, uuid.UUID] | None) -> str | None:
    if cursor is None:
        return None
    created_at, routine_id = cursor
    return encode_cursor({"created_at": created_at.isoformat(), "id": str(routine_id)})


@router.get("")
async def list_routines(
    context: HouseholdAccess,
    session: SessionDependency,
    active: bool = False,
    cursor: CursorQuery = None,
    limit: LimitQuery = 20,
) -> CursorPage[RoutineResponse]:
    await RoutineScheduler(session).catch_up(context.household)
    items, next_cursor = await RoutineService(session).page(
        context, active, parse_routine_cursor(cursor), limit
    )
    return CursorPage[RoutineResponse](items=items, next_cursor=encode_routine_cursor(next_cursor))


@router.post("", status_code=HTTPStatus.CREATED)
async def create_routine(
    payload: CreateRoutineRequest,
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
) -> RoutineResponse:
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=f"households.{context.household.id}.routines.create",
        key=idempotency_key,
        request_payload=payload.model_dump(mode="json"),
        response_model=RoutineResponse,
        operation=lambda: RoutineService(session).create(context, payload),
    )


@router.get("/{routine_id}")
async def get_routine(
    routine_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> RoutineResponse:
    return await RoutineService(session).get(context, routine_id)


@router.put("/{routine_id}")
async def update_routine(
    routine_id: uuid.UUID,
    payload: UpdateRoutineRequest,
    context: HouseholdAccess,
    session: SessionDependency,
) -> RoutineResponse:
    return await RoutineService(session).update(context, routine_id, payload)


@router.delete("/{routine_id}", status_code=HTTPStatus.NO_CONTENT)
async def end_routine(
    routine_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> None:
    await RoutineService(session).end(context, routine_id)
