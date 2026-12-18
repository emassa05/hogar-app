import uuid
from collections.abc import Iterable
from dataclasses import dataclass
from datetime import date, datetime, time

from sqlalchemy import ColumnElement, and_, exists, false, func, literal, or_, select, tuple_
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.modules.households.models import Membership, Restriction
from app.modules.tasks.models import Participation, Task, TaskEvent, TaskStatus
from app.modules.users.models import User

END_OF_DAY = time(23, 59, 59, 999999)


@dataclass(frozen=True, slots=True)
class LocalMoment:
    today: date
    time_of_day: time


@dataclass(frozen=True, slots=True)
class TaskFilters:
    statuses: frozenset[TaskStatus] = frozenset()
    assignee_id: uuid.UUID | None = None
    only_free: bool = False
    due_from: date | None = None
    due_to: date | None = None
    category_key: str | None = None
    routine_id: uuid.UUID | None = None


@dataclass(frozen=True, slots=True)
class TaskCursor:
    due_date: date
    due_time: time
    task_id: uuid.UUID


def effective_due_time() -> ColumnElement[time]:
    return func.coalesce(Task.due_time, literal(END_OF_DAY))


def overdue_condition(now: LocalMoment) -> ColumnElement[bool]:
    return and_(
        Task.completed_at.is_(None),
        or_(
            Task.due_date < now.today,
            and_(
                Task.due_date == now.today,
                Task.due_time.is_not(None),
                Task.due_time < now.time_of_day,
            ),
        ),
    )


def status_condition(status: TaskStatus, now: LocalMoment) -> ColumnElement[bool]:
    if status is TaskStatus.COMPLETED:
        return Task.completed_at.is_not(None)
    if status is TaskStatus.OVERDUE:
        return overdue_condition(now)
    return and_(Task.completed_at.is_(None), ~overdue_condition(now))


def has_participation(*conditions: ColumnElement[bool]) -> ColumnElement[bool]:
    return exists().where(Participation.task_id == Task.id, *conditions)


class TaskRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def add(self, task: Task) -> Task:
        self.session.add(task)
        await self.session.flush()
        return task

    def add_event(self, event: TaskEvent) -> None:
        self.session.add(event)

    async def get(
        self, household_id: uuid.UUID, task_id: uuid.UUID, *, for_update: bool = False
    ) -> Task | None:
        statement = (
            select(Task)
            .where(
                Task.id == task_id,
                Task.household_id == household_id,
                Task.deleted_at.is_(None),
            )
            .options(selectinload(Task.participations))
            .execution_options(populate_existing=True)
        )
        if for_update:
            statement = statement.with_for_update(of=Task)
        return await self.session.scalar(statement)

    async def page(
        self,
        household_id: uuid.UUID,
        filters: TaskFilters,
        now: LocalMoment,
        cursor: TaskCursor | None,
        limit: int,
    ) -> list[Task]:
        due_time = effective_due_time()
        statement = (
            select(Task)
            .where(
                Task.household_id == household_id,
                Task.deleted_at.is_(None),
                *self._filter_conditions(filters, now),
            )
            .options(selectinload(Task.participations))
            .order_by(Task.due_date, due_time, Task.id)
            .limit(limit)
        )
        if cursor is not None:
            statement = statement.where(
                tuple_(Task.due_date, due_time, Task.id)
                > tuple_(
                    literal(cursor.due_date), literal(cursor.due_time), literal(cursor.task_id)
                )
            )
        return list(await self.session.scalars(statement))

    @staticmethod
    def _filter_conditions(filters: TaskFilters, now: LocalMoment) -> list[ColumnElement[bool]]:
        conditions: list[ColumnElement[bool]] = []
        if filters.statuses:
            conditions.append(
                or_(false(), *(status_condition(status, now) for status in filters.statuses))
            )
        if filters.assignee_id is not None:
            conditions.append(has_participation(Participation.assignee_id == filters.assignee_id))
        if filters.only_free:
            conditions.append(
                has_participation(
                    Participation.assignee_id.is_(None), Participation.completed_at.is_(None)
                )
            )
        if filters.due_from is not None:
            conditions.append(Task.due_date >= filters.due_from)
        if filters.due_to is not None:
            conditions.append(Task.due_date <= filters.due_to)
        if filters.category_key is not None:
            conditions.append(Task.category_key == filters.category_key)
        if filters.routine_id is not None:
            conditions.append(Task.routine_id == filters.routine_id)
        return conditions

    async def similar(
        self,
        household_id: uuid.UUID,
        category_key: str,
        activity_key: str | None,
        first: date,
        last: date,
        limit: int,
    ) -> list[Task]:
        same_kind = Task.category_key == category_key
        if activity_key is not None:
            same_kind = or_(same_kind, Task.activity_key == activity_key)
        statement = (
            select(Task)
            .where(
                Task.household_id == household_id,
                Task.deleted_at.is_(None),
                Task.due_date.between(first, last),
                same_kind,
            )
            .options(selectinload(Task.participations))
            .order_by(Task.due_date, effective_due_time(), Task.id)
            .limit(limit)
        )
        return list(await self.session.scalars(statement))

    async def events_page(
        self, task_id: uuid.UUID, cursor: tuple[datetime, uuid.UUID] | None, limit: int
    ) -> list[TaskEvent]:
        statement = (
            select(TaskEvent)
            .where(TaskEvent.task_id == task_id)
            .order_by(TaskEvent.occurred_at, TaskEvent.id)
            .limit(limit)
        )
        if cursor is not None:
            occurred_at, event_id = cursor
            statement = statement.where(
                tuple_(TaskEvent.occurred_at, TaskEvent.id)
                > tuple_(literal(occurred_at, TaskEvent.occurred_at.type), literal(event_id))
            )
        return list(await self.session.scalars(statement))

    async def active_member_ids(
        self, household_id: uuid.UUID, user_ids: Iterable[uuid.UUID]
    ) -> set[uuid.UUID]:
        rows = await self.session.scalars(
            select(Membership.user_id).where(
                Membership.household_id == household_id,
                Membership.user_id.in_(list(user_ids)),
                Membership.left_at.is_(None),
            )
        )
        return set(rows)

    async def restrictions_of(
        self, household_id: uuid.UUID, user_ids: Iterable[uuid.UUID]
    ) -> list[tuple[uuid.UUID, Restriction]]:
        rows = await self.session.execute(
            select(Membership.user_id, Restriction)
            .join(Restriction, Restriction.membership_id == Membership.id)
            .where(
                Membership.household_id == household_id,
                Membership.user_id.in_(list(user_ids)),
                Membership.left_at.is_(None),
            )
            .order_by(Restriction.created_at)
        )
        return [(user_id, restriction) for user_id, restriction in rows]

    async def people(
        self, household_id: uuid.UUID, user_ids: Iterable[uuid.UUID]
    ) -> list[tuple[User, Membership | None]]:
        ids = list(user_ids)
        if not ids:
            return []
        rows = await self.session.execute(
            select(User, Membership)
            .outerjoin(
                Membership,
                and_(
                    Membership.user_id == User.id,
                    Membership.household_id == household_id,
                    Membership.left_at.is_(None),
                ),
            )
            .where(User.id.in_(ids))
        )
        return [(user, membership) for user, membership in rows]
