import uuid
from collections.abc import Iterable
from datetime import date, datetime

from sqlalchemy import or_, select, tuple_, update
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.modules.households.models import Membership
from app.modules.routines.models import Routine
from app.modules.tasks.models import Task


class RoutineRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def add(self, routine: Routine) -> Routine:
        self.session.add(routine)
        await self.session.flush()
        return routine

    async def get(
        self, household_id: uuid.UUID, routine_id: uuid.UUID, *, for_update: bool = False
    ) -> Routine | None:
        statement = (
            select(Routine)
            .where(Routine.id == routine_id, Routine.household_id == household_id)
            .execution_options(populate_existing=True)
        )
        if for_update:
            statement = statement.with_for_update()
        return await self.session.scalar(statement)

    async def page(
        self,
        household_id: uuid.UUID,
        active_on: date | None,
        cursor: tuple[datetime, uuid.UUID] | None,
        limit: int,
    ) -> list[Routine]:
        statement = (
            select(Routine)
            .where(Routine.household_id == household_id)
            .order_by(Routine.created_at, Routine.id)
            .limit(limit)
        )
        if active_on is not None:
            statement = statement.where(
                Routine.ended_at.is_(None),
                or_(Routine.ends_on.is_(None), Routine.ends_on >= active_on),
            )
        if cursor is not None:
            statement = statement.where(tuple_(Routine.created_at, Routine.id) > tuple_(*cursor))
        return list(await self.session.scalars(statement))

    async def pending_generation(self, household_id: uuid.UUID, horizon: date) -> list[Routine]:
        statement = (
            select(Routine)
            .where(
                Routine.household_id == household_id,
                Routine.ended_at.is_(None),
                or_(Routine.generated_until.is_(None), Routine.generated_until < horizon),
                or_(
                    Routine.ends_on.is_(None),
                    Routine.generated_until.is_(None),
                    Routine.ends_on > Routine.generated_until,
                ),
            )
            .order_by(Routine.created_at, Routine.id)
            .with_for_update(skip_locked=True)
        )
        return list(await self.session.scalars(statement))

    async def memberships(
        self, household_id: uuid.UUID, user_ids: Iterable[uuid.UUID]
    ) -> dict[uuid.UUID, Membership]:
        ids = list(user_ids)
        if not ids:
            return {}
        rows = await self.session.scalars(
            select(Membership)
            .where(
                Membership.household_id == household_id,
                Membership.user_id.in_(ids),
                Membership.left_at.is_(None),
            )
            .options(
                selectinload(Membership.availability_slots),
                selectinload(Membership.availability_exceptions),
                selectinload(Membership.restrictions),
            )
        )
        return {membership.user_id: membership for membership in rows}

    async def occurrence_dates(self, routine_id: uuid.UUID, first: date, last: date) -> set[date]:
        rows = await self.session.scalars(
            select(Task.due_date).where(
                Task.routine_id == routine_id,
                Task.due_date.between(first, last),
                Task.deleted_at.is_(None),
            )
        )
        return set(rows)

    async def remove_pending_occurrences(
        self, routine_id: uuid.UUID, from_date: date, removed_at: datetime
    ) -> None:
        await self.session.execute(
            update(Task)
            .where(
                Task.routine_id == routine_id,
                Task.due_date >= from_date,
                Task.completed_at.is_(None),
                Task.deleted_at.is_(None),
            )
            .values(deleted_at=removed_at, updated_at=removed_at)
            .execution_options(synchronize_session=False)
        )
