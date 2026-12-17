import uuid
from datetime import date, timedelta
from typing import Annotated

from fastapi import APIRouter, Query

from app.common.clock import today_in
from app.common.database import SessionDependency
from app.common.errors import ValidationFailedError
from app.common.pagination import CursorQuery, LimitQuery
from app.common.schemas import CursorPage
from app.modules.households.dependencies import HouseholdAccess
from app.modules.load.periods import (
    DateSpan,
    PeriodGranularity,
    end_of_day,
    period_span,
    start_of_day,
)
from app.modules.load.router import FIRST_QUERY_DAY, LAST_QUERY_DAY, DayQuery
from app.modules.routines.scheduler import RoutineScheduler
from app.modules.statistics.repository import HistoryFilters
from app.modules.statistics.schemas import (
    HouseholdEventResponse,
    StatisticsPeriod,
    StatisticsResponse,
)
from app.modules.statistics.service import StatisticsService
from app.modules.tasks.models import TaskEventType
from app.modules.tasks.router import encode_event_cursor, parse_event_cursor

MAX_RANGE_DAYS = 366
MAX_WEEKLY_SERIES_DAYS = 92

FromQuery = Annotated[date | None, Query(alias="from", ge=FIRST_QUERY_DAY, le=LAST_QUERY_DAY)]
ToQuery = Annotated[date | None, Query(alias="to", ge=FIRST_QUERY_DAY, le=LAST_QUERY_DAY)]
TypesQuery = Annotated[
    str | None, Query(max_length=200, description="Uno o varios separados por coma.")
]

router = APIRouter(prefix="/households/{household_id}", tags=["Estadísticas e historial"])


def ensure_ordered(first: date | None, last: date | None) -> None:
    if first is not None and last is not None and last < first:
        raise ValidationFailedError.single(
            "query.to", "out_of_range", "`to` cannot be before `from`."
        )


def custom_span(first: date | None, last: date | None) -> DateSpan:
    if first is None or last is None:
        raise ValidationFailedError.single(
            "query.from" if first is None else "query.to",
            "required",
            "Custom periods need `from` and `to`.",
        )
    ensure_ordered(first, last)
    if last - first >= timedelta(days=MAX_RANGE_DAYS):
        raise ValidationFailedError.single(
            "query.to", "out_of_range", "The range cannot exceed 366 days."
        )
    return DateSpan(first, last)


def custom_granularity(span: DateSpan) -> PeriodGranularity:
    if span.end - span.start < timedelta(days=MAX_WEEKLY_SERIES_DAYS):
        return PeriodGranularity.WEEK
    return PeriodGranularity.MONTH


def parse_types(raw: str | None) -> frozenset[TaskEventType]:
    if raw is None:
        return frozenset()
    try:
        return frozenset(TaskEventType(value.strip()) for value in raw.split(","))
    except ValueError as error:
        raise ValidationFailedError.single(
            "query.types", "invalid_choice", "Unknown event type."
        ) from error


@router.get("/statistics")
async def get_statistics(
    context: HouseholdAccess,
    session: SessionDependency,
    period: StatisticsPeriod,
    date: DayQuery = None,
    from_day: FromQuery = None,
    to_day: ToQuery = None,
) -> StatisticsResponse:
    if period is StatisticsPeriod.CUSTOM:
        span = custom_span(from_day, to_day)
        granularity = custom_granularity(span)
    else:
        granularity = PeriodGranularity(period.value)
        span = period_span(granularity, date or today_in(context.household.timezone))
    await RoutineScheduler(session).catch_up(context.household)
    return await StatisticsService(session).summary(context, span, granularity)


@router.get("/history")
async def get_history(
    context: HouseholdAccess,
    session: SessionDependency,
    from_day: FromQuery = None,
    to_day: ToQuery = None,
    user_id: uuid.UUID | None = None,
    types: TypesQuery = None,
    cursor: CursorQuery = None,
    limit: LimitQuery = 20,
) -> CursorPage[HouseholdEventResponse]:
    ensure_ordered(from_day, to_day)
    timezone = context.household.timezone
    filters = HistoryFilters(
        since=start_of_day(from_day, timezone) if from_day else None,
        until=end_of_day(to_day, timezone) if to_day else None,
        user_id=user_id,
        types=parse_types(types),
    )
    items, next_cursor = await StatisticsService(session).history(
        context, filters, parse_event_cursor(cursor), limit
    )
    return CursorPage[HouseholdEventResponse](
        items=items, next_cursor=encode_event_cursor(next_cursor)
    )
