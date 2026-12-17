import uuid
from datetime import datetime

from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.notifications.models import NotificationSettings, NotificationType
from app.modules.notifications.repository import NotificationRepository
from app.modules.notifications.schemas import NotificationSettingsPayload, QuietHours

DEFAULT_REMINDER_LEAD_MINUTES = 60


def default_settings(user_id: uuid.UUID) -> NotificationSettings:
    return NotificationSettings(
        user_id=user_id,
        muted=False,
        muted_types=[],
        quiet_start=None,
        quiet_end=None,
        reminder_lead_minutes=DEFAULT_REMINDER_LEAD_MINUTES,
    )


def allows(
    settings: NotificationSettings, notification_type: NotificationType, local_moment: datetime
) -> bool:
    return not (
        settings.muted
        or notification_type in settings.muted_types
        or is_quiet(settings, local_moment)
    )


def is_quiet(settings: NotificationSettings, local_moment: datetime) -> bool:
    start, end = settings.quiet_start, settings.quiet_end
    if start is None or end is None:
        return False
    moment = local_moment.time()
    if start <= end:
        return start <= moment < end
    return moment >= start or moment < end


class NotificationSettingsService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.notifications = NotificationRepository(session)

    async def get(self, user_id: uuid.UUID) -> NotificationSettingsPayload:
        stored = await self.notifications.settings_of([user_id])
        settings = stored.get(user_id) or default_settings(user_id)
        return NotificationSettingsPayload(
            muted=settings.muted,
            muted_types=[NotificationType(value) for value in settings.muted_types],
            quiet_hours=QuietHours(start=settings.quiet_start, end=settings.quiet_end)
            if settings.quiet_start is not None and settings.quiet_end is not None
            else None,
            reminder_lead_minutes=settings.reminder_lead_minutes,
        )

    async def replace(
        self, user_id: uuid.UUID, payload: NotificationSettingsPayload
    ) -> NotificationSettingsPayload:
        quiet_hours = payload.quiet_hours
        await self.notifications.save_settings(
            user_id,
            {
                "muted": payload.muted,
                "muted_types": list(dict.fromkeys(payload.muted_types)),
                "quiet_start": quiet_hours.start if quiet_hours else None,
                "quiet_end": quiet_hours.end if quiet_hours else None,
                "reminder_lead_minutes": payload.reminder_lead_minutes,
            },
        )
        await self.session.commit()
        return await self.get(user_id)
