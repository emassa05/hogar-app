import uuid
from collections.abc import AsyncIterator
from datetime import timedelta

from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import today_in
from app.modules.dashboard.schemas import DashboardResponse, MyLoadResponse
from app.modules.households.dependencies import HouseholdContext
from app.modules.households.repository import HouseholdRepository
from app.modules.households.schemas import HouseholdSummaryResponse
from app.modules.load.calculation import LoadKind, load_figures
from app.modules.load.periods import PeriodGranularity, period_span
from app.modules.load.service import LoadService, date_range, of_member
from app.modules.tasks.models import TaskStatus
from app.modules.tasks.repository import TaskFilters
from app.modules.tasks.schemas import TaskResponse
from app.modules.tasks.task_service import TaskService

MAX_AVAILABLE_TASKS = 20
AVAILABLE_WINDOW_DAYS = 7
PAGE_SIZE = 100
OPEN_STATUSES = frozenset({TaskStatus.PENDING, TaskStatus.OVERDUE})


class DashboardService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.households = HouseholdRepository(session)
        self.load = LoadService(session)
        self.tasks = TaskService(session)

    async def summary(self, context: HouseholdContext) -> DashboardResponse:
        household, user = context.household, context.user
        if user.active_household_id != household.id:
            user.active_household_id = household.id
            await self.session.commit()

        today = today_in(household.timezone)
        week = period_span(PeriodGranularity.WEEK, today)
        entries = await self.load.entries(household, week)
        capacity = await self.load.capacity_during(household, week)
        mine = [
            task
            async for task in self._tasks(
                context,
                TaskFilters(statuses=OPEN_STATUSES, assignee_id=user.id, due_to=today),
            )
            if has_open_part(task, user.id)
        ]
        return DashboardResponse(
            household=HouseholdSummaryResponse(
                id=household.id,
                name=household.name,
                my_role=context.membership.role,
                member_count=await self.households.count_active_members(household.id),
                created_at=household.created_at,
            ),
            week=date_range(week),
            my_load=MyLoadResponse(
                capacity_percent=capacity.get(user.id) if capacity else None,
                planned=load_figures(of_member(entries, LoadKind.PLANNED, user.id)),
                completed=load_figures(of_member(entries, LoadKind.COMPLETED, user.id)),
            ),
            overdue=[task for task in mine if task.status is TaskStatus.OVERDUE],
            today=[task for task in mine if task.status is TaskStatus.PENDING],
            available=await self._available(context),
        )

    async def _available(self, context: HouseholdContext) -> list[TaskResponse]:
        last_day = today_in(context.household.timezone) + timedelta(days=AVAILABLE_WINDOW_DAYS)
        filters = TaskFilters(statuses=OPEN_STATUSES, only_free=True, due_to=last_day)
        available: list[TaskResponse] = []
        async for task in self._tasks(context, filters):
            if not participates(task, context.user.id):
                available.append(task)
            if len(available) == MAX_AVAILABLE_TASKS:
                break
        return available

    async def _tasks(
        self, context: HouseholdContext, filters: TaskFilters
    ) -> AsyncIterator[TaskResponse]:
        cursor = None
        while True:
            tasks, cursor = await self.tasks.page(context, filters, cursor, PAGE_SIZE)
            for task in tasks:
                yield task
            if cursor is None:
                return


def participates(task: TaskResponse, user_id: uuid.UUID) -> bool:
    return any(
        participation.assignee is not None and participation.assignee.user_id == user_id
        for participation in task.participations
    )


def has_open_part(task: TaskResponse, user_id: uuid.UUID) -> bool:
    return any(
        participation.assignee is not None
        and participation.assignee.user_id == user_id
        and participation.completed_at is None
        for participation in task.participations
    )
