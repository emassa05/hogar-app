import uuid
from enum import StrEnum

from app.common.schemas import ApiModel
from app.modules.households.schemas import UserReference
from app.modules.load.schemas import DateRange, LoadFigures
from app.modules.tasks.schemas import TaskEventResponse


class StatisticsPeriod(StrEnum):
    WEEK = "week"
    MONTH = "month"
    CUSTOM = "custom"


class StatisticsTotals(ApiModel):
    completed_count: int
    overdue_count: int
    reassigned_count: int
    unplanned_count: int
    planned: LoadFigures
    completed: LoadFigures


class MemberStatisticsResponse(StatisticsTotals):
    member: UserReference
    capacity_percent: int | None


class StatisticsPoint(ApiModel):
    range: DateRange
    members: list[MemberStatisticsResponse]


class StatisticsResponse(ApiModel):
    range: DateRange
    members: list[MemberStatisticsResponse]
    totals: StatisticsTotals
    series: list[StatisticsPoint]


class HistoryTask(ApiModel):
    id: uuid.UUID
    title: str
    is_deleted: bool


class HouseholdEventResponse(TaskEventResponse):
    task: HistoryTask
