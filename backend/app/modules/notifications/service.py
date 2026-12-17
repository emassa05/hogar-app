import uuid
from datetime import datetime
from typing import Any
from zoneinfo import ZoneInfo

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import utc_now
from app.common.errors import ErrorCode, NotFoundError, ValidationFailedError
from app.common.pagination import decode_cursor, encode_cursor
from app.modules.households.models import Household
from app.modules.notifications.models import Notification, NotificationType
from app.modules.notifications.repository import NotificationRepository
from app.modules.notifications.schemas import NotificationPageResponse, NotificationResponse
from app.modules.notifications.settings_service import allows, default_settings


class NotificationService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.notifications = NotificationRepository(session)

    async def notify(
        self,
        recipient_ids: list[uuid.UUID],
        household_id: uuid.UUID,
        notification_type: NotificationType,
        title: str,
        body: str,
        data: dict[str, Any],
    ) -> None:
        now = utc_now()
        timezone = await self.session.scalar(
            select(Household.timezone).where(Household.id == household_id),
            execution_options={"autoflush": False},
        )
        local_now = now.astimezone(ZoneInfo(timezone)) if timezone else now
        settings = await self.notifications.settings_of(recipient_ids)
        self.notifications.add_all(
            [
                Notification(
                    user_id=recipient_id,
                    household_id=household_id,
                    type=notification_type,
                    title=title,
                    body=body,
                    data=data,
                    created_at=now,
                )
                for recipient_id in recipient_ids
                if allows(
                    settings.get(recipient_id) or default_settings(recipient_id),
                    notification_type,
                    local_now,
                )
            ]
        )

    async def list(
        self,
        user_id: uuid.UUID,
        household_id: uuid.UUID | None,
        unread_only: bool,
        cursor: str | None,
        limit: int,
    ) -> NotificationPageResponse:
        rows = await self.notifications.page(
            user_id, household_id, unread_only, _cursor_position(cursor), limit + 1
        )
        items = rows[:limit]
        next_cursor = (
            encode_cursor({"created_at": items[-1].created_at, "id": items[-1].id})
            if len(rows) > limit
            else None
        )
        return NotificationPageResponse(
            items=[NotificationResponse.model_validate(item) for item in items],
            next_cursor=next_cursor,
            unread_count=await self.notifications.count_unread(user_id, household_id),
        )

    async def mark_read(self, user_id: uuid.UUID, notification_id: uuid.UUID) -> None:
        notification = await self.notifications.get_owned(notification_id, user_id)
        if notification is None:
            raise NotFoundError(ErrorCode.NOT_FOUND, "Notification not found.")
        if notification.read_at is None:
            notification.read_at = utc_now()
        await self.session.commit()

    async def mark_all_read(self, user_id: uuid.UUID, household_id: uuid.UUID | None) -> None:
        await self.notifications.mark_all_read(user_id, household_id, utc_now())
        await self.session.commit()


def _cursor_position(cursor: str | None) -> tuple[datetime, uuid.UUID] | None:
    if cursor is None:
        return None
    position = decode_cursor(cursor)
    try:
        return datetime.fromisoformat(position["created_at"]), uuid.UUID(position["id"])
    except (KeyError, TypeError, ValueError) as error:
        raise ValidationFailedError.single(
            "query.cursor", "invalid_format", "Invalid cursor."
        ) from error
