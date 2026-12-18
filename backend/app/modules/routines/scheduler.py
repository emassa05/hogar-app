import uuid
from datetime import date, datetime, time, timedelta

from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import today_in, utc_now
from app.modules.households.models import DayPeriod, Household, Membership, Role
from app.modules.households.profile_service import is_active
from app.modules.households.repository import HouseholdRepository
from app.modules.notifications.models import NotificationType
from app.modules.notifications.service import NotificationService
from app.modules.routines.models import AssignmentMode, Routine
from app.modules.routines.recurrence import RecurrenceRule
from app.modules.routines.repository import RoutineRepository
from app.modules.tasks.models import (
    Participation,
    Task,
    TaskEvent,
    TaskEventType,
    TaskKind,
    TaskOrigin,
)
from app.modules.tasks.task_service import restriction_blocks

HORIZON_DAYS = 28
AFTERNOON_STARTS = time(13)
EVENING_STARTS = time(20)


def horizon_end(today: date) -> date:
    return today + timedelta(days=HORIZON_DAYS - 1)


def recurrence_rule(routine: Routine) -> RecurrenceRule:
    return RecurrenceRule(
        frequency=routine.frequency,
        starts_on=routine.starts_on,
        ends_on=routine.ends_on,
        weekdays=tuple(routine.weekdays or ()),
        day_of_month=routine.day_of_month,
        interval_days=routine.interval_days,
    )


def period_of(moment: time) -> DayPeriod:
    if moment >= EVENING_STARTS:
        return DayPeriod.EVENING
    if moment >= AFTERNOON_STARTS:
        return DayPeriod.AFTERNOON
    return DayPeriod.MORNING


def is_available(membership: Membership, day: date, due_time: time | None) -> bool:
    period = period_of(due_time) if due_time else None
    for exception in membership.availability_exceptions:
        if exception.date == day and exception.period in (None, period):
            return exception.available
    if not membership.availability_slots:
        return True
    return any(
        slot.weekday == day.weekday() and (period is None or slot.period is period)
        for slot in membership.availability_slots
    )


def can_take(membership: Membership, routine: Routine, day: date) -> bool:
    return not any(
        is_active(restriction, day)
        and restriction_blocks(restriction, routine.category_key, routine.activity_key)
        for restriction in membership.restrictions
    )


class RoutineScheduler:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.routines = RoutineRepository(session)

    async def catch_up(self, household: Household) -> None:
        today = today_in(household.timezone)
        pending = await self.routines.pending_generation(household.id, horizon_end(today))
        for routine in pending:
            await self.generate(routine, today)
        if pending:
            await self.session.commit()

    async def regenerate(self, routine: Routine, today: date) -> None:
        now = utc_now()
        await self.routines.remove_pending_occurrences(routine.id, today, now)
        routine.generated_until = today - timedelta(days=1)
        await self.generate(routine, today)

    async def generate(self, routine: Routine, today: date) -> None:
        last = horizon_end(today)
        first = max(today, routine.starts_on)
        if routine.generated_until is not None:
            first = max(first, routine.generated_until + timedelta(days=1))
        memberships = await self.routines.memberships(routine.household_id, routine.member_ids)
        existing = await self.routines.occurrence_dates(routine.id, first, last)
        now = utc_now()
        without_candidate: list[Task] = []
        for day in recurrence_rule(routine).dates_between(first, last):
            if day in existing:
                continue
            assignee_id = self._assignee(routine, memberships, day)
            task = self._add_occurrence(routine, day, assignee_id, now)
            if assignee_id is None and routine.assignment_mode is not AssignmentMode.FREE:
                without_candidate.append(task)
        if without_candidate:
            await self._notify_without_candidate(routine, without_candidate)
        routine.generated_until = last
        await self.session.flush()

    def _assignee(
        self, routine: Routine, memberships: dict[uuid.UUID, Membership], day: date
    ) -> uuid.UUID | None:
        if routine.assignment_mode is AssignmentMode.FREE:
            return None
        if routine.assignment_mode is AssignmentMode.FIXED:
            [member_id] = routine.member_ids
            fixed = memberships.get(member_id)
            return member_id if fixed is not None and can_take(fixed, routine, day) else None
        count = len(routine.member_ids)
        for offset in range(count):
            turn = (routine.next_turn + offset) % count
            membership = memberships.get(routine.member_ids[turn])
            if (
                membership is not None
                and can_take(membership, routine, day)
                and is_available(membership, day, routine.due_time)
            ):
                routine.next_turn = (turn + 1) % count
                return routine.member_ids[turn]
        routine.next_turn = (routine.next_turn + 1) % count
        return None

    def _add_occurrence(
        self, routine: Routine, day: date, assignee_id: uuid.UUID | None, now: datetime
    ) -> Task:
        task = Task(
            id=uuid.uuid4(),
            household_id=routine.household_id,
            title=routine.title,
            description=routine.description,
            category_key=routine.category_key,
            activity_key=routine.activity_key,
            due_date=day,
            due_time=routine.due_time,
            estimated_duration_minutes=routine.estimated_duration_minutes,
            effort=routine.effort,
            mental_load=routine.mental_load,
            priority=routine.priority,
            kind=TaskKind.INDIVIDUAL,
            origin=TaskOrigin.ROUTINE,
            routine_id=routine.id,
            created_by=routine.created_by,
            created_at=now,
            updated_at=now,
            participations=[Participation(position=0, assignee_id=assignee_id)],
        )
        self.session.add(task)
        self.session.add(
            TaskEvent(
                task_id=task.id,
                household_id=routine.household_id,
                type=TaskEventType.CREATED,
                actor_id=None,
                occurred_at=now,
                data={
                    "routine_id": str(routine.id),
                    "assignee_user_ids": [str(assignee_id)] if assignee_id else [],
                },
            )
        )
        return task

    async def _notify_without_candidate(self, routine: Routine, tasks: list[Task]) -> None:
        members = await HouseholdRepository(self.session).active_members(routine.household_id)
        first_day = f"{tasks[0].due_date:%d-%m-%Y}"
        await NotificationService(self.session).notify(
            [user.id for membership, user in members if membership.role is Role.ADMIN],
            routine.household_id,
            NotificationType.ROUTINE_WITHOUT_CANDIDATE,
            f"«{routine.title}» quedó sin responsable",
            f"Nadie puede asumirla el {first_day}."
            if len(tasks) == 1
            else f"Nadie puede asumirla en {len(tasks)} fechas, desde el {first_day}.",
            {"routine_id": str(routine.id), "task_id": str(tasks[0].id)},
        )
