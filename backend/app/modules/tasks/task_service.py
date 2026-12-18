import uuid
from collections.abc import Iterable
from datetime import date, datetime, time, timedelta
from enum import StrEnum
from statistics import fmean
from typing import Any
from zoneinfo import ZoneInfo

from sqlalchemy import Row
from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import utc_now
from app.common.errors import (
    ConflictError,
    ErrorCode,
    ForbiddenError,
    NotFoundError,
    PreconditionFailedError,
    UnprocessableError,
    ValidationFailedError,
)
from app.modules.catalog.data import ACTIVITIES_BY_KEY, CATEGORIES_BY_KEY
from app.modules.households.dependencies import HouseholdContext
from app.modules.households.models import Membership, Restriction, RestrictionTargetType
from app.modules.households.profile_service import is_active
from app.modules.households.schemas import UserReference
from app.modules.notifications.models import NotificationType
from app.modules.notifications.service import NotificationService
from app.modules.swaps.models import CancellationReason
from app.modules.swaps.repository import cancel_pending_swaps
from app.modules.tasks.models import (
    Participation,
    Task,
    TaskEvent,
    TaskEventType,
    TaskKind,
    TaskOrigin,
    TaskStatus,
)
from app.modules.tasks.repository import (
    END_OF_DAY,
    LocalMoment,
    TaskCursor,
    TaskFilters,
    TaskRepository,
)
from app.modules.tasks.schemas import (
    CompleteParticipationRequest,
    CreateTaskRequest,
    CreateUnplannedTaskRequest,
    ParticipationResponse,
    SimilarTaskResponse,
    TaskEventResponse,
    TaskResponse,
    UpdateTaskRequest,
)
from app.modules.users.models import User


def local_moment(timezone: str) -> LocalMoment:
    local = utc_now().astimezone(ZoneInfo(timezone))
    return LocalMoment(today=local.date(), time_of_day=local.time().replace(tzinfo=None))


def schedule_status(task: Task, now: LocalMoment) -> TaskStatus:
    due_time = task.due_time or END_OF_DAY
    if (task.due_date, due_time) < (now.today, now.time_of_day):
        return TaskStatus.OVERDUE
    return TaskStatus.PENDING


def task_status(task: Task, now: LocalMoment) -> TaskStatus:
    if task.completed_at is not None:
        return TaskStatus.COMPLETED
    return schedule_status(task, now)


def restriction_blocks(
    restriction: Restriction, category_key: str, activity_key: str | None
) -> bool:
    if restriction.target_type is RestrictionTargetType.CATEGORY:
        return restriction.target_key == category_key
    return activity_key is not None and restriction.target_key == activity_key


def json_value(value: Any) -> Any:
    if isinstance(value, StrEnum):
        return value.value
    if isinstance(value, time):
        return value.strftime("%H:%M")
    if isinstance(value, date | datetime):
        return value.isoformat()
    return value


UNPLANNED_LOOKBACK_DAYS = 7
SIMILAR_WINDOW_DAYS = 1
MAX_SIMILAR_TASKS = 5


def task_not_found() -> NotFoundError:
    return NotFoundError(ErrorCode.TASK_NOT_FOUND, "Task not found.")


def participation_not_available() -> ConflictError:
    return ConflictError(
        ErrorCode.PARTICIPATION_NOT_AVAILABLE, "Participation is no longer available."
    )


def participation_not_owned() -> ForbiddenError:
    return ForbiddenError(
        ErrorCode.PARTICIPATION_NOT_OWNED, "Participation belongs to someone else."
    )


def already_participating() -> ConflictError:
    return ConflictError(message="User already has a participation in this task.")


class TaskService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.tasks = TaskRepository(session)

    async def page(
        self,
        context: HouseholdContext,
        filters: TaskFilters,
        cursor: TaskCursor | None,
        limit: int,
    ) -> tuple[list[TaskResponse], TaskCursor | None]:
        now = local_moment(context.household.timezone)
        tasks = await self.tasks.page(context.household.id, filters, now, cursor, limit + 1)
        next_cursor = None
        if len(tasks) > limit:
            tasks = tasks[:limit]
            last = tasks[-1]
            next_cursor = TaskCursor(last.due_date, last.due_time or END_OF_DAY, last.id)
        return await self._responses(context, tasks), next_cursor

    async def get(self, context: HouseholdContext, task_id: uuid.UUID) -> TaskResponse:
        return await self._response(context, await self._task(context, task_id))

    async def create(self, context: HouseholdContext, request: CreateTaskRequest) -> TaskResponse:
        validate_catalog(request.category_key, request.activity_key)
        assignee_ids = request.assignee_user_ids
        if not context.is_admin and any(user_id != context.user.id for user_id in assignee_ids):
            context.require_admin()
        await self.ensure_active_members(context, assignee_ids)
        await self.ensure_not_restricted(
            context, assignee_ids, request.category_key, request.activity_key
        )

        now = utc_now()
        task = Task(
            id=uuid.uuid4(),
            household_id=context.household.id,
            title=request.title,
            description=request.description,
            category_key=request.category_key,
            activity_key=request.activity_key,
            due_date=request.due_date,
            due_time=request.due_time,
            estimated_duration_minutes=request.estimated_duration_minutes,
            effort=request.effort,
            mental_load=request.mental_load,
            priority=request.priority,
            kind=request.kind,
            origin=TaskOrigin.MANUAL,
            created_by=context.user.id,
            created_at=now,
            updated_at=now,
            participations=[
                Participation(
                    position=position,
                    assignee_id=assignee_ids[position] if position < len(assignee_ids) else None,
                )
                for position in range(request.resolved_participant_count)
            ],
        )
        await self.tasks.add(task)
        self._record(
            context,
            task,
            TaskEventType.CREATED,
            {"assignee_user_ids": [str(user_id) for user_id in assignee_ids]},
            now,
        )
        await self.session.flush()
        return await self._response(context, task)

    async def create_unplanned(
        self, context: HouseholdContext, request: CreateUnplannedTaskRequest
    ) -> TaskResponse:
        validate_catalog(request.category_key, request.activity_key)
        today = local_moment(context.household.timezone).today
        earliest = today - timedelta(days=UNPLANNED_LOOKBACK_DAYS)
        if not earliest <= request.performed_on <= today:
            raise UnprocessableError(
                ErrorCode.UNPLANNED_TASK_OUT_OF_RANGE,
                "Unplanned tasks must have been done in the last 7 days.",
                details={"min_date": earliest.isoformat(), "max_date": today.isoformat()},
            )
        if not request.confirm_despite_similar:
            await self._ensure_no_similar(context, request)

        now = utc_now()
        task = Task(
            id=uuid.uuid4(),
            household_id=context.household.id,
            title=request.title,
            category_key=request.category_key,
            activity_key=request.activity_key,
            due_date=request.performed_on,
            estimated_duration_minutes=request.actual_duration_minutes,
            effort=request.effort,
            mental_load=request.mental_load,
            priority=request.priority,
            kind=TaskKind.INDIVIDUAL,
            origin=TaskOrigin.UNPLANNED,
            performed_on=request.performed_on,
            created_by=context.user.id,
            created_at=now,
            updated_at=now,
            completed_at=now,
            participations=[
                Participation(
                    position=0,
                    assignee_id=context.user.id,
                    completed_at=now,
                    actual_duration_minutes=request.actual_duration_minutes,
                )
            ],
        )
        await self.tasks.add(task)
        self._record(
            context,
            task,
            TaskEventType.CREATED,
            {"assignee_user_ids": [str(context.user.id)]},
            now,
        )
        self._record(
            context,
            task,
            TaskEventType.COMPLETED,
            {
                "participation_id": str(task.participations[0].id),
                "actual_duration_minutes": request.actual_duration_minutes,
                "task_completed": True,
            },
            now + timedelta(microseconds=1),
        )
        await self.session.flush()
        return await self._response(context, task)

    async def _ensure_no_similar(
        self, context: HouseholdContext, request: CreateUnplannedTaskRequest
    ) -> None:
        window = timedelta(days=SIMILAR_WINDOW_DAYS)
        similar = await self.tasks.similar(
            context.household.id,
            request.category_key,
            request.activity_key,
            request.performed_on - window,
            request.performed_on + window,
            MAX_SIMILAR_TASKS,
        )
        if not similar:
            return
        references = await self.references(
            context,
            {
                participation.assignee_id
                for task in similar
                for participation in task.participations
                if participation.assignee_id is not None
            },
        )
        raise ConflictError(
            ErrorCode.SIMILAR_TASKS_FOUND,
            "There are similar tasks around that date.",
            details={
                "similar_tasks": [
                    SimilarTaskResponse(
                        task_id=task.id,
                        title=task.title,
                        date=task.due_date,
                        assignees=[
                            references[participation.assignee_id]
                            for participation in task.participations
                            if participation.assignee_id in references
                        ],
                    ).model_dump(mode="json")
                    for task in similar
                ]
            },
        )

    async def update(
        self, context: HouseholdContext, task_id: uuid.UUID, request: UpdateTaskRequest
    ) -> TaskResponse:
        task = await self._task(context, task_id, for_update=True)
        ensure_editable(task)
        if request.version != task.version:
            raise PreconditionFailedError(
                ErrorCode.VERSION_CONFLICT,
                "Task was modified by someone else.",
                details={"current_version": task.version},
            )
        changes = {
            field: (getattr(task, field), value)
            for field, value in request.changes().items()
            if getattr(task, field) != value
        }
        if not changes:
            return await self._response(context, task)

        category_key = request.category_key or task.category_key
        activity_key = (
            request.activity_key
            if "activity_key" in request.model_fields_set
            else task.activity_key
        )
        validate_catalog(category_key, activity_key)
        if "category_key" in changes or "activity_key" in changes:
            await self.ensure_not_restricted(
                context,
                [
                    participation.assignee_id
                    for participation in task.participations
                    if participation.assignee_id is not None and participation.completed_at is None
                ],
                category_key,
                activity_key,
            )

        now = utc_now()
        for field, (_, value) in changes.items():
            setattr(task, field, value)
        task.updated_at = now
        self._record(
            context,
            task,
            TaskEventType.UPDATED,
            {
                "changes": {
                    field: [json_value(old), json_value(new)]
                    for field, (old, new) in changes.items()
                }
            },
            now,
        )
        await self.session.commit()
        return await self._response(context, task)

    async def delete(self, context: HouseholdContext, task_id: uuid.UUID) -> None:
        task = await self._task(context, task_id, for_update=True)
        now = utc_now()
        task.deleted_at = now
        task.updated_at = now
        self._record(context, task, TaskEventType.DELETED, {}, now)
        cancelled_swaps = await cancel_pending_swaps(
            self.session, CancellationReason.TASK_DELETED, now, task_ids=[task.id]
        )
        await self._notify_cancelled_swaps(context, cancelled_swaps, f"Se eliminó «{task.title}».")
        await self.session.commit()

    async def take(
        self, context: HouseholdContext, task_id: uuid.UUID, participation_id: uuid.UUID
    ) -> TaskResponse:
        task = await self._task(context, task_id, for_update=True)
        participation = find_participation(task, participation_id)
        if participation.assignee_id is not None or participation.completed_at is not None:
            raise participation_not_available()
        ensure_not_participating(task, context.user.id)
        await self.ensure_not_restricted(
            context, [context.user.id], task.category_key, task.activity_key
        )

        now = utc_now()
        participation.assignee_id = context.user.id
        task.updated_at = now
        self._record(
            context,
            task,
            TaskEventType.TAKEN,
            {"participation_id": str(participation.id), "to_user_id": str(context.user.id)},
            now,
        )
        await self.session.flush()
        return await self._response(context, task)

    async def release(
        self, context: HouseholdContext, task_id: uuid.UUID, participation_id: uuid.UUID
    ) -> TaskResponse:
        task = await self._task(context, task_id, for_update=True)
        participation = find_participation(task, participation_id)
        if participation.assignee_id != context.user.id:
            raise participation_not_owned()
        if participation.completed_at is not None:
            raise participation_not_available()

        now = utc_now()
        participation.assignee_id = None
        task.updated_at = now
        self._record(
            context,
            task,
            TaskEventType.RELEASED,
            {"participation_id": str(participation.id), "from_user_id": str(context.user.id)},
            now,
        )
        await self.session.commit()
        return await self._response(context, task)

    async def assign(
        self,
        context: HouseholdContext,
        task_id: uuid.UUID,
        participation_id: uuid.UUID,
        user_id: uuid.UUID | None,
    ) -> TaskResponse:
        context.require_admin()
        task = await self._task(context, task_id, for_update=True)
        participation = find_participation(task, participation_id)
        if participation.completed_at is not None:
            raise participation_not_available()
        if participation.assignee_id == user_id:
            return await self._response(context, task)
        if user_id is not None:
            await self.ensure_active_members(context, [user_id])
            ensure_not_participating(task, user_id)
            await self.ensure_not_restricted(
                context, [user_id], task.category_key, task.activity_key
            )

        now = utc_now()
        previous = participation.assignee_id
        participation.assignee_id = user_id
        task.updated_at = now
        self._record(
            context,
            task,
            TaskEventType.ASSIGNED,
            {
                "participation_id": str(participation.id),
                "from_user_id": str(previous) if previous else None,
                "to_user_id": str(user_id) if user_id else None,
            },
            now,
        )
        await self.session.commit()
        return await self._response(context, task)

    async def complete(
        self,
        context: HouseholdContext,
        task_id: uuid.UUID,
        participation_id: uuid.UUID,
        request: CompleteParticipationRequest,
    ) -> TaskResponse:
        task = await self._task(context, task_id, for_update=True)
        participation = find_participation(task, participation_id)
        if participation.assignee_id != context.user.id:
            raise participation_not_owned()
        if participation.completed_at is not None:
            raise participation_not_available()

        now = utc_now()
        participation.completed_at = now
        participation.actual_duration_minutes = request.actual_duration_minutes
        if all(item.completed_at is not None for item in task.participations):
            task.completed_at = now
        task.updated_at = now
        cancelled_swaps = await cancel_pending_swaps(
            self.session,
            CancellationReason.TASK_COMPLETED,
            now,
            participation_ids=[participation.id],
        )
        await self._notify_cancelled_swaps(context, cancelled_swaps, f"Se completó «{task.title}».")
        self._record(
            context,
            task,
            TaskEventType.COMPLETED,
            {
                "participation_id": str(participation.id),
                "actual_duration_minutes": request.actual_duration_minutes,
                "task_completed": task.completed_at is not None,
            },
            now,
        )
        await self.session.flush()
        return await self._response(context, task)

    async def events(
        self,
        context: HouseholdContext,
        task_id: uuid.UUID,
        cursor: tuple[datetime, uuid.UUID] | None,
        limit: int,
    ) -> tuple[list[TaskEventResponse], tuple[datetime, uuid.UUID] | None]:
        task = await self._task(context, task_id)
        events = await self.tasks.events_page(task.id, cursor, limit + 1)
        next_cursor = None
        if len(events) > limit:
            events = events[:limit]
            next_cursor = (events[-1].occurred_at, events[-1].id)
        references = await self.references(
            context, {event.actor_id for event in events if event.actor_id is not None}
        )
        return [
            TaskEventResponse(
                id=event.id,
                type=event.type,
                actor=references.get(event.actor_id) if event.actor_id else None,
                occurred_at=event.occurred_at,
                data=event.data,
            )
            for event in events
        ], next_cursor

    async def _task(
        self, context: HouseholdContext, task_id: uuid.UUID, *, for_update: bool = False
    ) -> Task:
        task = await self.tasks.get(context.household.id, task_id, for_update=for_update)
        if task is None:
            raise task_not_found()
        return task

    async def ensure_active_members(
        self, context: HouseholdContext, user_ids: Iterable[uuid.UUID]
    ) -> None:
        requested = set(user_ids)
        if not requested:
            return
        if requested - await self.tasks.active_member_ids(context.household.id, requested):
            raise NotFoundError(ErrorCode.MEMBER_NOT_FOUND, "Member not found.")

    async def ensure_not_restricted(
        self,
        context: HouseholdContext,
        user_ids: Iterable[uuid.UUID],
        category_key: str,
        activity_key: str | None,
    ) -> None:
        requested = list(user_ids)
        if not requested:
            return
        today = local_moment(context.household.timezone).today
        for user_id, restriction in await self.tasks.restrictions_of(
            context.household.id, requested
        ):
            if is_active(restriction, today) and restriction_blocks(
                restriction, category_key, activity_key
            ):
                raise ConflictError(
                    ErrorCode.ASSIGNEE_RESTRICTED,
                    "Assignee has an active restriction on this task.",
                    details={"user_id": str(user_id), "restriction_id": str(restriction.id)},
                )

    async def _notify_cancelled_swaps(
        self,
        context: HouseholdContext,
        cancelled: Iterable[Row[uuid.UUID, uuid.UUID]],
        reason: str,
    ) -> None:
        for swap_request_id, requester_id in cancelled:
            if requester_id == context.user.id:
                continue
            await NotificationService(self.session).notify(
                [requester_id],
                context.household.id,
                NotificationType.SWAP_RESOLVED,
                "Tu solicitud se canceló",
                reason,
                {"swap_request_id": str(swap_request_id)},
            )

    def _record(
        self,
        context: HouseholdContext,
        task: Task,
        event_type: TaskEventType,
        data: dict[str, Any],
        occurred_at: datetime,
    ) -> None:
        self.tasks.add_event(
            TaskEvent(
                task_id=task.id,
                household_id=context.household.id,
                type=event_type,
                actor_id=context.user.id,
                occurred_at=occurred_at,
                data=data,
            )
        )

    async def _response(self, context: HouseholdContext, task: Task) -> TaskResponse:
        return (await self._responses(context, [task]))[0]

    async def _responses(self, context: HouseholdContext, tasks: list[Task]) -> list[TaskResponse]:
        user_ids = {task.created_by for task in tasks} | {
            participation.assignee_id
            for task in tasks
            for participation in task.participations
            if participation.assignee_id is not None
        }
        references = await self.references(context, user_ids)
        now = local_moment(context.household.timezone)
        return [task_response(task, references, now) for task in tasks]

    async def references(
        self, context: HouseholdContext, user_ids: Iterable[uuid.UUID]
    ) -> dict[uuid.UUID, UserReference]:
        return {
            user.id: user_reference(user, membership)
            for user, membership in await self.tasks.people(context.household.id, user_ids)
        }


def validate_catalog(category_key: str, activity_key: str | None) -> None:
    if category_key not in CATEGORIES_BY_KEY:
        raise ValidationFailedError.single("body.category_key", "unknown_key", "Unknown category.")
    if activity_key is None:
        return
    activity = ACTIVITIES_BY_KEY.get(activity_key)
    if activity is None:
        raise ValidationFailedError.single("body.activity_key", "unknown_key", "Unknown activity.")
    if activity.category_key != category_key:
        raise ValidationFailedError.single(
            "body.activity_key",
            "conflicting_values",
            "Activity does not belong to the category.",
        )


def ensure_editable(task: Task) -> None:
    if task.completed_at is not None:
        raise ConflictError(ErrorCode.TASK_COMPLETED_LOCKED, "Completed tasks cannot be edited.")


def ensure_not_participating(task: Task, user_id: uuid.UUID) -> None:
    if any(participation.assignee_id == user_id for participation in task.participations):
        raise already_participating()


def find_participation(task: Task, participation_id: uuid.UUID) -> Participation:
    for participation in task.participations:
        if participation.id == participation_id:
            return participation
    raise NotFoundError(message="Participation not found.")


def user_reference(user: User, membership: Membership | None) -> UserReference:
    return UserReference(
        user_id=user.id,
        display_name=membership.nickname if membership and membership.nickname else user.name,
        avatar=user.avatar,
        is_active=membership is not None,
    )


def task_response(
    task: Task, references: dict[uuid.UUID, UserReference], now: LocalMoment
) -> TaskResponse:
    activity = ACTIVITIES_BY_KEY.get(task.activity_key) if task.activity_key else None
    pending_status = schedule_status(task, now)
    durations = [
        participation.actual_duration_minutes
        for participation in task.participations
        if participation.actual_duration_minutes is not None
    ]
    return TaskResponse(
        id=task.id,
        household_id=task.household_id,
        title=task.title,
        description=task.description,
        category_key=task.category_key,
        category_name=CATEGORIES_BY_KEY[task.category_key].name,
        activity_key=task.activity_key,
        activity_name=activity.name if activity else None,
        due_date=task.due_date,
        due_time=task.due_time,
        estimated_duration_minutes=task.estimated_duration_minutes,
        effort=task.effort,
        mental_load=task.mental_load,
        priority=task.priority,
        kind=task.kind,
        status=task_status(task, now),
        origin=task.origin,
        participations=[
            ParticipationResponse(
                id=participation.id,
                assignee=(
                    references.get(participation.assignee_id) if participation.assignee_id else None
                ),
                status=(TaskStatus.COMPLETED if participation.completed_at else pending_status),
                completed_at=participation.completed_at,
                actual_duration_minutes=participation.actual_duration_minutes,
            )
            for participation in task.participations
        ],
        reference_duration_minutes=fmean(durations) if durations else None,
        load_share=1 / len(task.participations),
        routine_id=task.routine_id,
        performed_on=task.performed_on,
        created_by=references[task.created_by],
        created_at=task.created_at,
        updated_at=task.updated_at,
        completed_at=task.completed_at,
        version=task.version,
    )
