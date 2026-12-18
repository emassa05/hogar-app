from dataclasses import dataclass
from datetime import UTC, date, datetime, time, timedelta
from enum import StrEnum
from zoneinfo import ZoneInfo

DAYS_PER_WEEK = 7


class PeriodGranularity(StrEnum):
    WEEK = "week"
    MONTH = "month"


@dataclass(frozen=True, slots=True)
class DateSpan:
    start: date
    end: date

    def __contains__(self, day: date) -> bool:
        return self.start <= day <= self.end


def period_span(granularity: PeriodGranularity, day: date) -> DateSpan:
    if granularity is PeriodGranularity.WEEK:
        start = day - timedelta(days=day.weekday())
        return DateSpan(start, start + timedelta(days=DAYS_PER_WEEK - 1))
    start = day.replace(day=1)
    following_month = (start + timedelta(days=31)).replace(day=1)
    return DateSpan(start, following_month - timedelta(days=1))


def previous_span(granularity: PeriodGranularity, span: DateSpan) -> DateSpan:
    return period_span(granularity, span.start - timedelta(days=1))


def start_of_day(day: date, timezone: str) -> datetime:
    return datetime.combine(day, time.min, tzinfo=ZoneInfo(timezone)).astimezone(UTC)


def end_of_day(day: date, timezone: str) -> datetime:
    return start_of_day(day + timedelta(days=1), timezone)
