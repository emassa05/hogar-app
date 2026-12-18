import asyncio
import logging
from collections.abc import Iterator
from datetime import UTC, datetime, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import Integer, cast, func, literal, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.common.clock import utc_now
from app.modules.households.models import Household, Membership
from app.modules.load.calculation import due_moment
from app.modules.notifications.models import (
    Notification,
    NotificationScan,
    NotificationSettings,
    NotificationType,
)
from app.modules.notifications.settings_service import (
    DEFAULT_REMINDER_LEAD_MINUTES,
    allows,
    default_settings,
)
from app.modules.tasks.models import Participation, Task

SCAN_NAME = NotificationType.TASK_DUE.value
TIMEZONE_MARGIN = timedelta(days=1)
MINUTES_PER_DAY = 1440

logger = logging.getLogger(__name__)


async def run_due_notices(
    session_factory: async_sessionmaker[AsyncSession], interval_seconds: int
) -> None:
    while True:
        try:
            async with session_factory() as session:
                await send_due_notices(session, utc_now())
        except Exception:
            logger.exception("Due notices scan failed")
        await asyncio.sleep(interval_seconds)


async def send_due_notices(session: AsyncSession, now: datetime) -> None:
    await session.execute(
        insert(NotificationScan).values(name=SCAN_NAME, scanned_until=now).on_conflict_do_nothing()
    )
    scan = await session.scalar(
        select(NotificationScan)
        .where(NotificationScan.name == SCAN_NAME)
        .with_for_update(skip_locked=True)
    )
    if scan is not None and scan.scanned_until < now:
        notices = [
            notice(task, participation, notification_type, now)
            for task, participation, timezone, settings in await pending_participations(
                session, scan.scanned_until, now
            )
            for notification_type in notices_due(task, timezone, settings, scan.scanned_until, now)
        ]
        if notices:
            await session.execute(insert(Notification).on_conflict_do_nothing(), notices)
        scan.scanned_until = now
    await session.commit()


def notices_due(
    task: Task, timezone: str, settings: NotificationSettings, since: datetime, now: datetime
) -> Iterator[NotificationType]:
    due = due_moment(task, timezone).astimezone(UTC)
    local_now = now.astimezone(ZoneInfo(timezone))
    lead = settings.reminder_lead_minutes
    if since < due <= now and allows(settings, NotificationType.TASK_DUE, local_now):
        yield NotificationType.TASK_DUE
    if (
        lead is not None
        and since < due - timedelta(minutes=lead) <= now < due
        and allows(settings, NotificationType.TASK_REMINDER, local_now)
    ):
        yield NotificationType.TASK_REMINDER


async def pending_participations(
    session: AsyncSession, since: datetime, until: datetime
) -> list[tuple[Task, Participation, str, NotificationSettings]]:
    lead_days = (
        func.coalesce(NotificationSettings.reminder_lead_minutes, DEFAULT_REMINDER_LEAD_MINUTES)
        / MINUTES_PER_DAY
    )
    rows = await session.execute(
        select(Task, Participation, Household.timezone, Membership.user_id, NotificationSettings)
        .join(Participation, Participation.task_id == Task.id)
        .join(Household, Household.id == Task.household_id)
        .join(
            Membership,
            (Membership.household_id == Task.household_id)
            & (Membership.user_id == Participation.assignee_id)
            & Membership.left_at.is_(None),
        )
        .outerjoin(NotificationSettings, NotificationSettings.user_id == Membership.user_id)
        .where(
            Task.due_date >= (since - TIMEZONE_MARGIN).date(),
            Task.due_date
            <= literal((until + TIMEZONE_MARGIN).date()) + cast(func.ceil(lead_days), Integer),
            Task.deleted_at.is_(None),
            Participation.completed_at.is_(None),
        )
    )
    return [
        (task, participation, timezone, settings or default_settings(user_id))
        for task, participation, timezone, user_id, settings in rows
    ]


def notice(
    task: Task, participation: Participation, notification_type: NotificationType, now: datetime
) -> dict[str, object]:
    is_reminder = notification_type is NotificationType.TASK_REMINDER
    time_label = f" a las {task.due_time:%H:%M}" if task.due_time else ""
    return {
        "user_id": participation.assignee_id,
        "household_id": task.household_id,
        "type": notification_type,
        "title": f"«{task.title}» {'vence pronto' if is_reminder else 'quedó atrasada'}",
        "body": f"{'Vence' if is_reminder else 'Venció'} el {task.due_date:%d-%m-%Y}{time_label}.",
        "data": {"task_id": str(task.id)},
        "dedup_key": f"{notification_type}:{task.id}:{task.due_date}:{task.due_time}",
        "created_at": now,
    }
