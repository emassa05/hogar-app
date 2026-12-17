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
from app.modules.swaps.models import SwapStatus
from app.modules.swaps.repository import SwapCursor, SwapDirection
from app.modules.swaps.schemas import CreateSwapRequest, SwapRequestResponse
from app.modules.swaps.swap_service import SwapService

router = APIRouter(prefix="/households/{household_id}/swap-requests", tags=["Intercambios"])


def parse_swap_cursor(raw: str | None) -> SwapCursor | None:
    if raw is None:
        return None
    position = decode_cursor(raw)
    try:
        return datetime.fromisoformat(position["created_at"]), uuid.UUID(position["id"])
    except (KeyError, TypeError, ValueError) as error:
        raise ValidationFailedError.single(
            "query.cursor", "invalid_format", "Invalid cursor."
        ) from error


def encode_swap_cursor(cursor: SwapCursor | None) -> str | None:
    if cursor is None:
        return None
    created_at, request_id = cursor
    return encode_cursor({"created_at": created_at.isoformat(), "id": str(request_id)})


@router.get("")
async def list_swap_requests(
    context: HouseholdAccess,
    session: SessionDependency,
    status: SwapStatus | None = None,
    direction: SwapDirection | None = None,
    cursor: CursorQuery = None,
    limit: LimitQuery = 20,
) -> CursorPage[SwapRequestResponse]:
    items, next_cursor = await SwapService(session).page(
        context, direction, status, parse_swap_cursor(cursor), limit
    )
    return CursorPage[SwapRequestResponse](items=items, next_cursor=encode_swap_cursor(next_cursor))


@router.post("", status_code=HTTPStatus.CREATED)
async def create_swap_request(
    payload: CreateSwapRequest,
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
) -> SwapRequestResponse:
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=f"households.{context.household.id}.swap_requests.create",
        key=idempotency_key,
        request_payload=payload.model_dump(mode="json"),
        response_model=SwapRequestResponse,
        operation=lambda: SwapService(session).create(context, payload),
    )


@router.get("/{swap_request_id}")
async def get_swap_request(
    swap_request_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> SwapRequestResponse:
    return await SwapService(session).get(context, swap_request_id)


@router.post("/{swap_request_id}/accept")
async def accept_swap_request(
    swap_request_id: uuid.UUID,
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
) -> SwapRequestResponse:
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=f"swap_requests.{swap_request_id}.accept",
        key=idempotency_key,
        request_payload={},
        response_model=SwapRequestResponse,
        operation=lambda: SwapService(session).accept(context, swap_request_id),
    )


@router.post("/{swap_request_id}/decline")
async def decline_swap_request(
    swap_request_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> SwapRequestResponse:
    return await SwapService(session).decline(context, swap_request_id)


@router.post("/{swap_request_id}/cancel")
async def cancel_swap_request(
    swap_request_id: uuid.UUID, context: HouseholdAccess, session: SessionDependency
) -> SwapRequestResponse:
    return await SwapService(session).cancel(context, swap_request_id)
