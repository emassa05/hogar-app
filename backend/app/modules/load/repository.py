import uuid
from datetime import datetime

from sqlalchemy import and_, func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.modules.households.models import Membership
from app.modules.load.periods import DateSpan, end_of_day, start_of_day
from app.modules.tasks.models import Participation, Task
from app.modules.tasks.repository import has_participation


class LoadRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def tasks_in(self, household_id: uuid.UUID, span: DateSpan, timezone: str) -> list[Task]:
        return list(
            await self.session.scalars(
                select(Task)
                .where(
                    Task.household_id == household_id,
                    or_(
                        Task.due_date.between(span.start, span.end),
                        has_participation(
                            and_(
                                Participation.completed_at >= start_of_day(span.start, timezone),
                                Participation.completed_at < end_of_day(span.end, timezone),
                            )
                        ),
                    ),
                )
                .options(selectinload(Task.participations))
                .order_by(Task.due_date, Task.id)
                .execution_options(populate_existing=True)
            )
        )

    async def membership_changes_after(self, household_id: uuid.UUID, moment: datetime) -> int:
        changes = await self.session.scalar(
            select(
                func.count().filter(Membership.joined_at > moment)
                + func.count().filter(Membership.left_at > moment)
            ).where(Membership.household_id == household_id)
        )
        return int(changes or 0)

    async def was_ever_member(self, household_id: uuid.UUID, user_id: uuid.UUID) -> bool:
        found = await self.session.scalar(
            select(Membership.id)
            .where(Membership.household_id == household_id, Membership.user_id == user_id)
            .limit(1)
        )
        return found is not None
