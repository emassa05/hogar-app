import asyncio
import logging
from datetime import datetime, timedelta

from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.common.clock import utc_now
from app.modules.households.models import Household, Membership
from app.modules.load.calculation import due_moment
from app.modules.notifications.models import Notification, NotificationScan, NotificationType
from app.modules.tasks.models import Participation, Task

SCAN_NAME = NotificationType.TASK_DUE.value
TIMEZONE_MARGIN = timedelta(days=1)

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
            due_notice(task, participation, now)
            for task, participation, timezone in await expired_between(
                session, scan.scanned_until, now
            )
            if scan.scanned_until < due_moment(task, timezone) <= now
        ]
        if notices:
            await session.execute(insert(Notification).on_conflict_do_nothing(), notices)
        scan.scanned_until = now
    await session.commit()


async def expired_between(
    session: AsyncSession, since: datetime, until: datetime
) -> list[tuple[Task, Participation, str]]:
    rows = await session.execute(
        select(Task, Participation, Household.timezone)
        .join(Participation, Participation.task_id == Task.id)
        .join(Household, Household.id == Task.household_id)
        .join(
            Membership,
            (Membership.household_id == Task.household_id)
            & (Membership.user_id == Participation.assignee_id)
            & Membership.left_at.is_(None),
        )
        .where(
            Task.due_date.between(
                (since - TIMEZONE_MARGIN).date(), (until + TIMEZONE_MARGIN).date()
            ),
            Task.deleted_at.is_(None),
            Participation.completed_at.is_(None),
        )
    )
    return [(task, participation, timezone) for task, participation, timezone in rows]


def due_notice(task: Task, participation: Participation, now: datetime) -> dict[str, object]:
    time_label = f" a las {task.due_time:%H:%M}" if task.due_time else ""
    return {
        "user_id": participation.assignee_id,
        "household_id": task.household_id,
        "type": NotificationType.TASK_DUE,
        "title": f"«{task.title}» quedó atrasada",
        "body": f"Venció el {task.due_date:%d-%m-%Y}{time_label}.",
        "data": {"task_id": str(task.id)},
        "dedup_key": f"task_due:{task.id}:{task.due_date}:{task.due_time}",
        "created_at": now,
    }
