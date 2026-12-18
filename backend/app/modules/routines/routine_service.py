import uuid
from datetime import date, datetime, timedelta

from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import today_in, utc_now
from app.common.errors import ErrorCode, ForbiddenError, NotFoundError, PreconditionFailedError
from app.modules.households.dependencies import HouseholdContext
from app.modules.households.schemas import UserReference
from app.modules.routines.models import AssignmentMode, Routine
from app.modules.routines.recurrence import recurrence_label
from app.modules.routines.repository import RoutineRepository
from app.modules.routines.scheduler import RoutineScheduler, recurrence_rule
from app.modules.routines.schemas import (
    AssignmentSchema,
    CreateRoutineRequest,
    RecurrenceSchema,
    RoutineRequest,
    RoutineResponse,
    UpdateRoutineRequest,
)
from app.modules.tasks.task_service import TaskService, validate_catalog

NEXT_OCCURRENCE_LOOKAHEAD_DAYS = 400


def routine_not_found() -> NotFoundError:
    return NotFoundError(ErrorCode.ROUTINE_NOT_FOUND, "Routine not found.")


class RoutineService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.routines = RoutineRepository(session)
        self.scheduler = RoutineScheduler(session)
        self.tasks = TaskService(session)

    async def page(
        self,
        context: HouseholdContext,
        only_active: bool,
        cursor: tuple[datetime, uuid.UUID] | None,
        limit: int,
    ) -> tuple[list[RoutineResponse], tuple[datetime, uuid.UUID] | None]:
        today = today_in(context.household.timezone)
        routines = await self.routines.page(
            context.household.id, today if only_active else None, cursor, limit + 1
        )
        next_cursor = None
        if len(routines) > limit:
            routines = routines[:limit]
            next_cursor = (routines[-1].created_at, routines[-1].id)
        return await self._responses(context, routines), next_cursor

    async def get(self, context: HouseholdContext, routine_id: uuid.UUID) -> RoutineResponse:
        return (await self._responses(context, [await self._routine(context, routine_id)]))[0]

    async def create(
        self, context: HouseholdContext, request: CreateRoutineRequest
    ) -> RoutineResponse:
        await self._validate(context, request)
        today = today_in(context.household.timezone)
        now = utc_now()
        routine = Routine(
            id=uuid.uuid4(),
            household_id=context.household.id,
            created_by=context.user.id,
            created_at=now,
            updated_at=now,
            next_turn=0,
            **routine_values(request, today),
        )
        await self.routines.add(routine)
        await self.scheduler.generate(routine, today)
        return (await self._responses(context, [routine]))[0]

    async def update(
        self, context: HouseholdContext, routine_id: uuid.UUID, request: UpdateRoutineRequest
    ) -> RoutineResponse:
        routine = await self._routine(context, routine_id, for_update=True)
        if request.version != routine.version:
            raise PreconditionFailedError(
                ErrorCode.VERSION_CONFLICT,
                "Routine was modified by someone else.",
                details={"current_version": routine.version},
            )
        await self._validate(context, request)
        today = today_in(context.household.timezone)
        values = routine_values(request, routine.starts_on)
        if values["member_ids"] != routine.member_ids:
            routine.next_turn = 0
        for field, value in values.items():
            setattr(routine, field, value)
        routine.version += 1
        routine.updated_at = utc_now()
        if routine.ended_at is None:
            await self.scheduler.regenerate(routine, today)
        await self.session.commit()
        return (await self._responses(context, [routine]))[0]

    async def end(self, context: HouseholdContext, routine_id: uuid.UUID) -> None:
        routine = await self._routine(context, routine_id, for_update=True)
        if not context.is_admin and routine.created_by != context.user.id:
            raise ForbiddenError(
                ErrorCode.ADMIN_REQUIRED, "Only admins can end routines created by others."
            )
        if routine.ended_at is not None:
            return
        now = utc_now()
        await self.routines.remove_pending_occurrences(
            routine.id, today_in(context.household.timezone), now
        )
        routine.ended_at = now
        routine.updated_at = now
        await self.session.commit()

    async def _validate(self, context: HouseholdContext, request: RoutineRequest) -> None:
        validate_catalog(request.category_key, request.activity_key)
        assignment = request.assignment
        if assignment.mode is AssignmentMode.ROTATING:
            context.require_admin()
        if assignment.member_ids != [context.user.id] and assignment.mode is AssignmentMode.FIXED:
            context.require_admin()
        await self.tasks.ensure_active_members(context, assignment.member_ids)
        if assignment.mode is AssignmentMode.FIXED:
            await self.tasks.ensure_not_restricted(
                context, assignment.member_ids, request.category_key, request.activity_key
            )

    async def _routine(
        self, context: HouseholdContext, routine_id: uuid.UUID, *, for_update: bool = False
    ) -> Routine:
        routine = await self.routines.get(context.household.id, routine_id, for_update=for_update)
        if routine is None:
            raise routine_not_found()
        return routine

    async def _responses(
        self, context: HouseholdContext, routines: list[Routine]
    ) -> list[RoutineResponse]:
        user_ids = {routine.created_by for routine in routines} | {
            member_id for routine in routines for member_id in routine.member_ids
        }
        references = await self.tasks.references(context, user_ids)
        today = today_in(context.household.timezone)
        return [routine_response(routine, references, today) for routine in routines]


def routine_values(request: RoutineRequest, default_start: date) -> dict[str, object]:
    recurrence = request.recurrence
    return {
        "title": request.title,
        "description": request.description,
        "category_key": request.category_key,
        "activity_key": request.activity_key,
        "due_time": request.due_time,
        "estimated_duration_minutes": request.estimated_duration_minutes,
        "effort": request.effort,
        "mental_load": request.mental_load,
        "priority": request.priority,
        "frequency": recurrence.frequency,
        "weekdays": recurrence.weekdays,
        "day_of_month": recurrence.day_of_month,
        "interval_days": recurrence.interval_days,
        "starts_on": request.starts_on or default_start,
        "ends_on": request.ends_on,
        "assignment_mode": request.assignment.mode,
        "member_ids": list(request.assignment.member_ids),
    }


def next_occurrence(routine: Routine, today: date) -> date | None:
    if routine.ended_at is not None:
        return None
    first = max(today, routine.starts_on)
    last = first + timedelta(days=NEXT_OCCURRENCE_LOOKAHEAD_DAYS)
    return next(recurrence_rule(routine).dates_between(first, last), None)


def routine_response(
    routine: Routine, references: dict[uuid.UUID, UserReference], today: date
) -> RoutineResponse:
    return RoutineResponse(
        id=routine.id,
        title=routine.title,
        description=routine.description,
        category_key=routine.category_key,
        activity_key=routine.activity_key,
        due_time=routine.due_time,
        estimated_duration_minutes=routine.estimated_duration_minutes,
        effort=routine.effort,
        mental_load=routine.mental_load,
        priority=routine.priority,
        recurrence=RecurrenceSchema(
            frequency=routine.frequency,
            weekdays=routine.weekdays,
            day_of_month=routine.day_of_month,
            interval_days=routine.interval_days,
        ),
        recurrence_label=recurrence_label(
            routine.frequency,
            routine.weekdays or (),
            routine.day_of_month,
            routine.interval_days,
        ),
        starts_on=routine.starts_on,
        ends_on=routine.ends_on,
        assignment=AssignmentSchema(mode=routine.assignment_mode, member_ids=routine.member_ids),
        members=[references[member_id] for member_id in routine.member_ids],
        next_occurrence_on=next_occurrence(routine, today),
        created_by=references[routine.created_by],
        created_at=routine.created_at,
        version=routine.version,
    )
