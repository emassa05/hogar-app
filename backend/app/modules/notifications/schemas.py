import uuid
from datetime import datetime
from typing import Annotated, Any

from pydantic import Field

from app.common.schemas import ApiModel, CursorPage
from app.modules.notifications.models import NotificationType
from app.modules.tasks.schemas import LocalTime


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


class QuietHours(ApiModel):
    start: LocalTime
    end: LocalTime


class NotificationSettingsPayload(ApiModel):
    muted: bool
    muted_types: list[NotificationType]
    quiet_hours: QuietHours | None
    reminder_lead_minutes: Annotated[int, Field(ge=5, le=10080)] | None
