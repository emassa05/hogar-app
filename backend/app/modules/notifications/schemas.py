import uuid
from datetime import datetime
from typing import Any

from app.common.schemas import ApiModel, CursorPage
from app.modules.notifications.models import NotificationType


class NotificationResponse(ApiModel):
    id: uuid.UUID
    type: NotificationType
    household_id: uuid.UUID
    title: str
    body: str
    data: dict[str, Any]
    read_at: datetime | None
    created_at: datetime


class NotificationPageResponse(CursorPage[NotificationResponse]):
    unread_count: int
