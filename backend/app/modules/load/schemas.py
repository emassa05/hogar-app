import uuid
from datetime import date
from typing import Literal

from app.common.schemas import ApiModel
from app.modules.households.schemas import UserReference
from app.modules.load.periods import PeriodGranularity
from app.modules.tasks.models import Priority


class DateRange(ApiModel):
    start: date
    end: date


class LoadFigures(ApiModel):
    task_count: int
    occurrence_count: int
    duration_minutes: int
    effort_points: int
    mental_load_points: int
    load_index: float | None


class LoadPeriod(ApiModel):
    granularity: PeriodGranularity
    range: DateRange


class LoadTotals(ApiModel):
    planned: LoadFigures
    completed: LoadFigures


class MemberLoadResponse(ApiModel):
    member: UserReference
    capacity_percent: int | None
    planned: LoadFigures
    completed: LoadFigures
    previous_planned: LoadFigures
    previous_completed: LoadFigures
    planned_share_percent: float | None
    completed_share_percent: float | None
    deviation_points: float | None
    is_imbalanced: bool | None


class LoadDistributionResponse(ApiModel):
    period: LoadPeriod
    previous_period: LoadPeriod
    formula_version: str | None
    capacity_status: Literal["configured", "not_configured"]
    imbalance_threshold_percent: int | None
    members: list[MemberLoadResponse]
    totals: LoadTotals


class LoadBreakdownItem(ApiModel):
    task_id: uuid.UUID
    title: str
    category_name: str
    date: date
    duration_minutes: float
    effort: int
    mental_load: int
    load_share: float
    priority: Priority


class MemberLoadBreakdownResponse(ApiModel):
    member: UserReference
    kind: Literal["planned", "completed"]
    range: DateRange
    items: list[LoadBreakdownItem]
