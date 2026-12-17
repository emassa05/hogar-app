import uuid
from datetime import datetime
from typing import Annotated

from fastapi import APIRouter, Query

from app.common.database import SessionDependency
from app.common.errors import ValidationFailedError
from app.common.idempotency import IdempotencyKeyHeader, run_idempotent
from app.common.pagination import CursorQuery, LimitQuery, decode_cursor, encode_cursor
from app.modules.households.dependencies import HouseholdAccess
from app.modules.routines.scheduler import RoutineScheduler
from app.modules.suggestions.models import SuggestionStatus
from app.modules.suggestions.repository import SuggestionCursor
from app.modules.suggestions.schemas import (
    AgreementRequest,
    SuggestionPageResponse,
    SuggestionResponse,
)
from app.modules.suggestions.service import SuggestionService

router = APIRouter(prefix="/households/{household_id}/suggestions", tags=["Sugerencias"])

StatusQuery = Annotated[
    str | None, Query(max_length=100, description="Uno o varios separados por coma.")
]


def parse_statuses(raw: str | None) -> frozenset[SuggestionStatus]:
    if raw is None:
        return frozenset()
    try:
        return frozenset(SuggestionStatus(value.strip()) for value in raw.split(","))
    except ValueError as error:
        raise ValidationFailedError.single(
            "query.status", "invalid_choice", "Unknown suggestion status."
        ) from error


def parse_cursor(raw: str | None) -> SuggestionCursor | None:
    if raw is None:
        return None
    position = decode_cursor(raw)
    try:
        return datetime.fromisoformat(position["created_at"]), uuid.UUID(position["id"])
    except (KeyError, TypeError, ValueError) as error:
        raise ValidationFailedError.single(
            "query.cursor", "invalid_format", "Invalid cursor."
        ) from error


def encode_position(cursor: SuggestionCursor | None) -> str | None:
    if cursor is None:
        return None
    created_at, suggestion_id = cursor
    return encode_cursor({"created_at": created_at.isoformat(), "id": suggestion_id})


@router.get("")
async def list_suggestions(
    context: HouseholdAccess,
    session: SessionDependency,
    status: StatusQuery = None,
    cursor: CursorQuery = None,
    limit: LimitQuery = 20,
) -> SuggestionPageResponse:
    statuses, position = parse_statuses(status), parse_cursor(cursor)
    service = SuggestionService(session)
    await RoutineScheduler(session).catch_up(context.household)
    await service.refresh(context.household.id)
    items, next_cursor = await service.page(context, statuses, position, limit)
    return SuggestionPageResponse(
        items=items,
        next_cursor=encode_position(next_cursor),
        generation_status=await service.generation_status(context.household),
    )


@router.get("/{suggestion_id}")
async def get_suggestion(
    suggestion_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> SuggestionResponse:
    return await SuggestionService(session).get(context, suggestion_id)


@router.post("/{suggestion_id}/agreement")
async def answer_suggestion(
    suggestion_id: uuid.UUID,
    payload: AgreementRequest,
    context: HouseholdAccess,
    session: SessionDependency,
) -> SuggestionResponse:
    return await SuggestionService(session).agree(
        context, suggestion_id, accept=payload.decision == "accept"
    )


@router.post("/{suggestion_id}/approval")
async def approve_suggestion(
    suggestion_id: uuid.UUID,
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
) -> SuggestionResponse:
    context.require_admin()
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=f"suggestions.{suggestion_id}.approve",
        key=idempotency_key,
        request_payload={},
        response_model=SuggestionResponse,
        operation=lambda: SuggestionService(session).approve(context, suggestion_id),
    )


@router.post("/{suggestion_id}/dismissal")
async def dismiss_suggestion(
    suggestion_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> SuggestionResponse:
    return await SuggestionService(session).dismiss(context, suggestion_id)
