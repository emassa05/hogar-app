import uuid
from datetime import datetime
from enum import StrEnum
from typing import Annotated, Literal

from pydantic import StringConstraints

from app.common.schemas import ApiModel
from app.modules.households.schemas import UserReference

MAX_COMMENT_LENGTH = 1000
CommentText = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=MAX_COMMENT_LENGTH)
]
ModerationReason = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=200)
]


class CommentStatus(StrEnum):
    VISIBLE = "visible"
    MODERATED = "moderated"


class CommentPhotoResponse(ApiModel):
    id: uuid.UUID
    url: str
    content_type: Literal["image/jpeg", "image/png", "image/webp"]
    width: int
    height: int


class ModerationResponse(ApiModel):
    moderated_by: UserReference
    moderated_at: datetime
    reason: str


class CommentResponse(ApiModel):
    id: uuid.UUID
    author: UserReference
    status: CommentStatus
    text: str | None
    photos: list[CommentPhotoResponse]
    created_at: datetime
    edited_at: datetime | None
    moderation: ModerationResponse | None


class UpdateCommentRequest(ApiModel):
    text: CommentText


class ModerateCommentRequest(ApiModel):
    reason: ModerationReason
