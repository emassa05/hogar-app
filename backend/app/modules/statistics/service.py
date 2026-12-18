import uuid
from collections.abc import Iterable, Iterator
from dataclasses import dataclass
from datetime import date, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import utc_now
from app.modules.households.dependencies import HouseholdContext
from app.modules.households.models import Household
from app.modules.households.schemas import UserReference
from app.modules.load.calculation import (
    LoadEntry,
    LoadKind,
    due_moment,
    load_entries,
    load_figures,
)
from app.modules.load.periods import (
    DateSpan,
    PeriodGranularity,
    end_of_day,
    period_span,
    start_of_day,
)
from app.modules.load.service import LoadService, date_range, of_kind
from app.modules.statistics.repository import EventCursor, HistoryFilters, StatisticsRepository
from app.modules.statistics.schemas import (
    HistoryTask,
    HouseholdEventResponse,
    MemberStatisticsResponse,
    StatisticsPoint,
    StatisticsResponse,
    StatisticsTotals,
)
from app.modules.tasks.models import Task, TaskEvent, TaskEventType, TaskOrigin
from app.modules.tasks.task_service import TaskService


@dataclass(frozen=True, slots=True)
class Occurrence:
    user_id: uuid.UUID
    day: date


@dataclass(frozen=True, slots=True)
class Activity:
    entries: list[LoadEntry]
    overdue: list[Occurrence]
    reassigned: list[Occurrence]

    def within(self, span: DateSpan) -> "Activity":
        return Activity(
            entries=[entry for entry in self.entries if entry.day in span],
            overdue=[item for item in self.overdue if item.day in span],
            reassigned=[item for item in self.reassigned if item.day in span],
        )

    def of(self, user_id: uuid.UUID) -> "Activity":
        return Activity(
            entries=[entry for entry in self.entries if entry.user_id == user_id],
            overdue=[item for item in self.overdue if item.user_id == user_id],
            reassigned=[item for item in self.reassigned if item.user_id == user_id],
        )

    def user_ids(self) -> set[uuid.UUID]:
        return {entry.user_id for entry in self.entries} | {
            occurrence.user_id for occurrence in (*self.overdue, *self.reassigned)
        }

    def totals(self) -> StatisticsTotals:
        completed = of_kind(self.entries, LoadKind.COMPLETED)
        return StatisticsTotals(
            completed_count=len(completed),
            overdue_count=len(self.overdue),
            reassigned_count=len(self.reassigned),
            unplanned_count=sum(entry.task.origin is TaskOrigin.UNPLANNED for entry in completed),
            planned=load_figures(of_kind(self.entries, LoadKind.PLANNED)),
            completed=load_figures(completed),
        )


class StatisticsService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.statistics = StatisticsRepository(session)
        self.load = LoadService(session)
        self.tasks = TaskService(session)

    async def summary(
        self, context: HouseholdContext, span: DateSpan, granularity: PeriodGranularity
    ) -> StatisticsResponse:
        household = context.household
        activity = await self._activity(household, span)
        members = await self.load.members(context, activity.user_ids())
        return StatisticsResponse(
            range=date_range(span),
            members=await self._members(household, span, activity, members),
            totals=activity.totals(),
            series=[
                StatisticsPoint(
                    range=date_range(point),
                    members=await self._members(household, point, activity.within(point), members),
                )
                for point in split_span(span, granularity)
            ],
        )

    async def history(
        self,
        context: HouseholdContext,
        filters: HistoryFilters,
        cursor: EventCursor | None,
        limit: int,
    ) -> tuple[list[HouseholdEventResponse], EventCursor | None]:
        rows = await self.statistics.history(context.household.id, filters, cursor, limit + 1)
        next_cursor = None
        if len(rows) > limit:
            rows = rows[:limit]
            last, _ = rows[-1]
            next_cursor = (last.occurred_at, last.id)
        references = await self.tasks.references(
            context, {event.actor_id for event, _ in rows if event.actor_id is not None}
        )
        return [
            HouseholdEventResponse(
                id=event.id,
                type=event.type,
                actor=references.get(event.actor_id) if event.actor_id else None,
                occurred_at=event.occurred_at,
                data=event.data,
                task=HistoryTask(
                    id=task.id, title=task.title, is_deleted=task.deleted_at is not None
                ),
            )
            for event, task in rows
        ], next_cursor

    async def _activity(self, household: Household, span: DateSpan) -> Activity:
        tasks = await self.load.tasks_in(household, span)
        return Activity(
            entries=list(load_entries(tasks, household.timezone)),
            overdue=list(overdue_participations(tasks, household.timezone)),
            reassigned=await self._reassignments(household, span),
        ).within(span)

    async def _reassignments(self, household: Household, span: DateSpan) -> list[Occurrence]:
        events = await self.statistics.reassignment_events(
            household.id,
            start_of_day(span.start, household.timezone),
            end_of_day(span.end, household.timezone),
        )
        offered_tasks = await self.statistics.participation_tasks(
            {
                uuid.UUID(event.data["offered_participation_id"])
                for event in events
                if event.type is TaskEventType.SWAPPED
            }
        )
        zone = ZoneInfo(household.timezone)
        return [
            Occurrence(receiver, event.occurred_at.astimezone(zone).date())
            for event in events
            if (receiver := new_responsible(event, offered_tasks)) is not None
        ]

    async def _members(
        self,
        household: Household,
        span: DateSpan,
        activity: Activity,
        members: list[UserReference],
    ) -> list[MemberStatisticsResponse]:
        capacity = await self.load.capacity_at(
            household, span.start, start_of_day(span.start, household.timezone)
        )
        return [
            MemberStatisticsResponse(
                member=member,
                capacity_percent=capacity.get(member.user_id) if capacity else None,
                **dict(activity.of(member.user_id).totals()),
            )
            for member in members
        ]


def overdue_participations(tasks: Iterable[Task], timezone: str) -> Iterator[Occurrence]:
    now = utc_now()
    for task in tasks:
        if task.origin is TaskOrigin.UNPLANNED:
            continue
        due = due_moment(task, timezone)
        if due >= min(now, task.deleted_at or now):
            continue
        for participation in task.participations:
            completed_at = participation.completed_at
            if participation.assignee_id is not None and (
                completed_at is None or completed_at > due
            ):
                yield Occurrence(participation.assignee_id, task.due_date)


def new_responsible(
    event: TaskEvent, offered_tasks: dict[uuid.UUID, uuid.UUID]
) -> uuid.UUID | None:
    previous, following = event.data.get("from_user_id"), event.data.get("to_user_id")
    if previous is None or following is None:
        return None
    if event.type is TaskEventType.SWAPPED:
        offered = uuid.UUID(event.data["offered_participation_id"])
        if offered_tasks.get(offered) != event.task_id:
            return uuid.UUID(previous)
    return uuid.UUID(following)


def split_span(span: DateSpan, granularity: PeriodGranularity) -> Iterator[DateSpan]:
    start = span.start
    while start <= span.end:
        end = min(period_span(granularity, start).end, span.end)
        yield DateSpan(start, end)
        start = end + timedelta(days=1)
