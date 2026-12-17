import uuid
from datetime import date, datetime

from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import today_in, utc_now
from app.modules.catalog.data import CATEGORIES_BY_KEY
from app.modules.households.capacity_repository import CapacityRepository
from app.modules.households.dependencies import HouseholdContext
from app.modules.households.household_service import member_not_found
from app.modules.households.models import Household
from app.modules.households.repository import HouseholdRepository
from app.modules.households.schemas import UserReference
from app.modules.load.calculation import (
    FORMULA_VERSION,
    LoadEntry,
    LoadKind,
    deviation_points,
    is_imbalanced,
    load_entries,
    load_figures,
    share_percent,
)
from app.modules.load.periods import (
    DateSpan,
    PeriodGranularity,
    end_of_day,
    period_span,
    previous_span,
)
from app.modules.load.repository import LoadRepository
from app.modules.load.schemas import (
    DateRange,
    LoadBreakdownItem,
    LoadDistributionResponse,
    LoadPeriod,
    LoadTotals,
    MemberLoadBreakdownResponse,
    MemberLoadResponse,
)
from app.modules.tasks.models import Task
from app.modules.tasks.task_service import TaskService


class LoadService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.load = LoadRepository(session)
        self.capacities = CapacityRepository(session)
        self.households = HouseholdRepository(session)
        self.tasks = TaskService(session)

    async def distribution(
        self, context: HouseholdContext, granularity: PeriodGranularity, day: date | None
    ) -> LoadDistributionResponse:
        household = context.household
        today = today_in(household.timezone)
        span = period_span(granularity, day or today)
        previous = previous_span(granularity, span)
        entries = await self.entries(household, span)
        previous_entries = await self.entries(household, previous)
        planned_total = sum(e.load_index for e in entries if e.kind is LoadKind.PLANNED)
        completed_total = sum(e.load_index for e in entries if e.kind is LoadKind.COMPLETED)
        capacity = await self.capacity_during(household, span)
        threshold = household.imbalance_threshold_percent

        members = []
        for member in await self.members(context, {entry.user_id for entry in entries}):
            planned = of_member(entries, LoadKind.PLANNED, member.user_id)
            completed = of_member(entries, LoadKind.COMPLETED, member.user_id)
            planned_share = share_percent(planned, planned_total)
            capacity_percent = capacity.get(member.user_id) if capacity else None
            deviation = deviation_points(planned_share, capacity_percent)
            members.append(
                MemberLoadResponse(
                    member=member,
                    capacity_percent=capacity_percent,
                    planned=load_figures(planned),
                    completed=load_figures(completed),
                    previous_planned=load_figures(
                        of_member(previous_entries, LoadKind.PLANNED, member.user_id)
                    ),
                    previous_completed=load_figures(
                        of_member(previous_entries, LoadKind.COMPLETED, member.user_id)
                    ),
                    planned_share_percent=planned_share,
                    completed_share_percent=share_percent(completed, completed_total),
                    deviation_points=deviation,
                    is_imbalanced=is_imbalanced(deviation, threshold),
                )
            )
        return LoadDistributionResponse(
            period=LoadPeriod(granularity=granularity, range=date_range(span)),
            previous_period=LoadPeriod(granularity=granularity, range=date_range(previous)),
            formula_version=FORMULA_VERSION,
            capacity_status="configured" if capacity else "not_configured",
            imbalance_threshold_percent=threshold,
            members=members,
            totals=LoadTotals(
                planned=load_figures(of_kind(entries, LoadKind.PLANNED)),
                completed=load_figures(of_kind(entries, LoadKind.COMPLETED)),
            ),
        )

    async def member_breakdown(
        self,
        context: HouseholdContext,
        user_id: uuid.UUID,
        granularity: PeriodGranularity,
        day: date | None,
        kind: LoadKind,
    ) -> MemberLoadBreakdownResponse:
        if not await self.load.was_ever_member(context.household.id, user_id):
            raise member_not_found()
        references = await self.tasks.references(context, [user_id])
        span = period_span(granularity, day or today_in(context.household.timezone))
        entries = of_member(await self.entries(context.household, span), kind, user_id)
        return MemberLoadBreakdownResponse(
            member=references[user_id],
            kind=kind.value,
            range=date_range(span),
            items=[
                LoadBreakdownItem(
                    task_id=entry.task.id,
                    title=entry.task.title,
                    category_name=CATEGORIES_BY_KEY[entry.task.category_key].name,
                    date=entry.day,
                    duration_minutes=entry.minutes,
                    effort=entry.task.effort,
                    mental_load=entry.task.mental_load,
                    load_share=entry.share,
                    priority=entry.task.priority,
                )
                for entry in sorted(entries, key=lambda e: (e.day, e.task.title, e.task.id))
            ],
        )

    async def entries(self, household: Household, span: DateSpan) -> list[LoadEntry]:
        tasks = await self.tasks_in(household, span)
        return [entry for entry in load_entries(tasks, household.timezone) if entry.day in span]

    async def tasks_in(self, household: Household, span: DateSpan) -> list[Task]:
        return await self.load.tasks_in(household.id, span, household.timezone)

    async def capacity_during(
        self, household: Household, span: DateSpan
    ) -> dict[uuid.UUID, int] | None:
        today = today_in(household.timezone)
        day = today if today in span else span.end
        return await self.capacity_at(household, day, end_of_day(day, household.timezone))

    async def capacity_at(
        self, household: Household, day: date, composition_at: datetime
    ) -> dict[uuid.UUID, int] | None:
        changes = await self.load.membership_changes_after(
            household.id, min(composition_at, utc_now())
        )
        distribution = await self.capacities.applicable(
            household.id, household.capacity_membership_version - changes, day, upcoming=False
        )
        if distribution is None:
            return None
        return {
            uuid.UUID(allocation["member"]["user_id"]): allocation["percent"]
            for allocation in distribution.allocations
        }

    async def members(
        self, context: HouseholdContext, user_ids: set[uuid.UUID]
    ) -> list[UserReference]:
        active_ids = [
            user.id for _, user in await self.households.active_members(context.household.id)
        ]
        former_ids = user_ids - set(active_ids)
        references = await self.tasks.references(context, [*active_ids, *former_ids])
        former = sorted(
            (references[user_id] for user_id in former_ids),
            key=lambda member: (member.display_name, member.user_id),
        )
        return [references[user_id] for user_id in active_ids] + former


def date_range(span: DateSpan) -> DateRange:
    return DateRange(start=span.start, end=span.end)


def of_kind(entries: list[LoadEntry], kind: LoadKind) -> list[LoadEntry]:
    return [entry for entry in entries if entry.kind is kind]


def of_member(entries: list[LoadEntry], kind: LoadKind, user_id: uuid.UUID) -> list[LoadEntry]:
    return [entry for entry in of_kind(entries, kind) if entry.user_id == user_id]
