import uuid
from datetime import datetime
from http import HTTPStatus
from typing import Annotated

from fastapi import APIRouter, Depends, File, Form, UploadFile

from app.common.database import SessionDependency
from app.common.errors import UnsupportedMediaTypeError, ValidationFailedError
from app.common.idempotency import IdempotencyKeyHeader, run_idempotent
from app.common.pagination import CursorQuery, LimitQuery, decode_cursor, encode_cursor
from app.common.rate_limit import RateLimitKey, rate_limit
from app.common.schemas import CursorPage
from app.modules.comments.comment_service import CommentService
from app.modules.comments.repository import CommentCursor
from app.modules.comments.schemas import (
    MAX_COMMENT_LENGTH,
    CommentResponse,
    ModerateCommentRequest,
    UpdateCommentRequest,
)
from app.modules.households.dependencies import HouseholdAccess

router = APIRouter(
    prefix="/households/{household_id}/tasks/{task_id}/comments", tags=["Comentarios"]
)


def parse_comment_cursor(raw: str | None) -> CommentCursor | None:
    if raw is None:
        return None
    position = decode_cursor(raw)
    try:
        return datetime.fromisoformat(position["created_at"]), uuid.UUID(position["id"])
    except (KeyError, TypeError, ValueError) as error:
        raise ValidationFailedError.single(
            "query.cursor", "invalid_format", "Invalid cursor."
        ) from error


def encode_comment_cursor(cursor: CommentCursor | None) -> str | None:
    if cursor is None:
        return None
    created_at, comment_id = cursor
    return encode_cursor({"created_at": created_at.isoformat(), "id": str(comment_id)})


@router.get("")
async def list_comments(
    task_id: uuid.UUID,
    context: HouseholdAccess,
    session: SessionDependency,
    cursor: CursorQuery = None,
    limit: LimitQuery = 20,
) -> CursorPage[CommentResponse]:
    items, next_cursor = await CommentService(session).page(
        context, task_id, parse_comment_cursor(cursor), limit
    )
    return CursorPage[CommentResponse](items=items, next_cursor=encode_comment_cursor(next_cursor))


@router.post(
    "",
    status_code=HTTPStatus.CREATED,
    dependencies=[Depends(rate_limit("30/minute", "comments", RateLimitKey.USER))],
)
async def create_comment(
    task_id: uuid.UUID,
    text: Annotated[str, Form(max_length=MAX_COMMENT_LENGTH)],
    idempotency_key: IdempotencyKeyHeader,
    context: HouseholdAccess,
    session: SessionDependency,
    photos: Annotated[list[UploadFile] | None, File()] = None,
) -> CommentResponse:
    if photos:
        raise UnsupportedMediaTypeError(message="Photo attachments are not supported yet.")
    text = text.strip()
    if not text:
        raise ValidationFailedError.single("body.text", "required", "Write a comment.")
    return await run_idempotent(
        session,
        user_id=context.user.id,
        scope=f"tasks.{task_id}.comments.create",
        key=idempotency_key,
        request_payload={"text": text},
        response_model=CommentResponse,
        operation=lambda: CommentService(session).create(context, task_id, text),
    )


@router.patch("/{comment_id}")
async def update_comment(
    task_id: uuid.UUID,
    comment_id: uuid.UUID,
    payload: UpdateCommentRequest,
    context: HouseholdAccess,
    session: SessionDependency,
) -> CommentResponse:
    return await CommentService(session).update(context, task_id, comment_id, payload.text)


@router.delete("/{comment_id}", status_code=HTTPStatus.NO_CONTENT)
async def delete_comment(
    task_id: uuid.UUID,
    comment_id: uuid.UUID,
    context: HouseholdAccess,
    session: SessionDependency,
) -> None:
    await CommentService(session).delete(context, task_id, comment_id)


@router.post("/{comment_id}/moderation")
async def moderate_comment(
    task_id: uuid.UUID,
    comment_id: uuid.UUID,
    payload: ModerateCommentRequest,
    context: HouseholdAccess,
    session: SessionDependency,
) -> CommentResponse:
    return await CommentService(session).moderate(context, task_id, comment_id, payload.reason)
