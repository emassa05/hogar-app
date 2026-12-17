import uuid
from dataclasses import dataclass
from datetime import datetime

from sqlalchemy import String, cast, literal, or_, select, tuple_
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.tasks.models import Participation, Task, TaskEvent, TaskEventType

REASSIGNMENT_TYPES = (
    TaskEventType.ASSIGNED,
    TaskEventType.SWAPPED,
    TaskEventType.HANDED_OVER,
)
EventCursor = tuple[datetime, uuid.UUID]


@dataclass(frozen=True, slots=True)
class HistoryFilters:
    since: datetime | None = None
    until: datetime | None = None
    user_id: uuid.UUID | None = None
    types: frozenset[TaskEventType] = frozenset()


class StatisticsRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def reassignment_events(
        self, household_id: uuid.UUID, since: datetime, until: datetime
    ) -> list[TaskEvent]:
        return list(
            await self.session.scalars(
                select(TaskEvent).where(
                    TaskEvent.household_id == household_id,
                    TaskEvent.type.in_(REASSIGNMENT_TYPES),
                    TaskEvent.occurred_at >= since,
                    TaskEvent.occurred_at < until,
                )
            )
        )

    async def participation_tasks(
        self, participation_ids: set[uuid.UUID]
    ) -> dict[uuid.UUID, uuid.UUID]:
        rows = await self.session.execute(
            select(Participation.id, Participation.task_id).where(
                Participation.id.in_(participation_ids)
            )
        )
        return {row.id: row.task_id for row in rows}

    async def history(
        self,
        household_id: uuid.UUID,
        filters: HistoryFilters,
        cursor: EventCursor | None,
        limit: int,
    ) -> list[tuple[TaskEvent, Task]]:
        statement = (
            select(TaskEvent, Task)
            .join(Task, Task.id == TaskEvent.task_id)
            .where(TaskEvent.household_id == household_id)
            .order_by(TaskEvent.occurred_at.desc(), TaskEvent.id.desc())
            .limit(limit)
        )
        if filters.since is not None:
            statement = statement.where(TaskEvent.occurred_at >= filters.since)
        if filters.until is not None:
            statement = statement.where(TaskEvent.occurred_at < filters.until)
        if filters.types:
            statement = statement.where(TaskEvent.type.in_(filters.types))
        if filters.user_id is not None:
            statement = statement.where(
                or_(
                    TaskEvent.actor_id == filters.user_id,
                    cast(TaskEvent.data, String).contains(str(filters.user_id)),
                )
            )
        if cursor is not None:
            occurred_at, event_id = cursor
            statement = statement.where(
                tuple_(TaskEvent.occurred_at, TaskEvent.id)
                < tuple_(literal(occurred_at, TaskEvent.occurred_at.type), literal(event_id))
            )
        return [(event, task) for event, task in await self.session.execute(statement)]
