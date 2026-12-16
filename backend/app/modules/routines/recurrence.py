import calendar
from collections.abc import Iterator, Sequence
from dataclasses import dataclass
from datetime import date, timedelta

from app.modules.catalog.data import Frequency

WEEKDAY_NAMES = ("lunes", "martes", "miércoles", "jueves", "viernes", "sábado", "domingo")
WORKING_DAYS = (0, 1, 2, 3, 4)


@dataclass(frozen=True, slots=True)
class RecurrenceRule:
    frequency: Frequency
    starts_on: date
    ends_on: date | None = None
    weekdays: Sequence[int] = ()
    day_of_month: int | None = None
    interval_days: int | None = None

    def dates_between(self, first: date, last: date) -> Iterator[date]:
        start = max(first, self.starts_on)
        end = last if self.ends_on is None else min(last, self.ends_on)
        day = start
        while day <= end:
            if self.falls_on(day):
                yield day
            day += timedelta(days=1)

    def falls_on(self, day: date) -> bool:
        if day < self.starts_on or (self.ends_on is not None and day > self.ends_on):
            return False
        match self.frequency:
            case Frequency.DAILY:
                return True
            case Frequency.WEEKLY:
                return day.weekday() in self.weekdays
            case Frequency.MONTHLY:
                return day.day == monthly_day(day.year, day.month, self.day_of_month or 1)
            case Frequency.INTERVAL:
                return (day - self.starts_on).days % (self.interval_days or 1) == 0


def monthly_day(year: int, month: int, day_of_month: int) -> int:
    return min(day_of_month, calendar.monthrange(year, month)[1])


def recurrence_label(
    frequency: Frequency,
    weekdays: Sequence[int] = (),
    day_of_month: int | None = None,
    interval_days: int | None = None,
) -> str:
    match frequency:
        case Frequency.DAILY:
            return "Todos los días"
        case Frequency.WEEKLY:
            return weekly_label(sorted(set(weekdays)))
        case Frequency.MONTHLY:
            return f"El día {day_of_month} de cada mes"
        case Frequency.INTERVAL:
            return f"Cada {interval_days} días"


def weekly_label(weekdays: list[int]) -> str:
    if len(weekdays) == len(WEEKDAY_NAMES):
        return "Todos los días"
    if tuple(weekdays) == WORKING_DAYS:
        return "De lunes a viernes"
    names = [WEEKDAY_NAMES[weekday] for weekday in weekdays]
    text = names[0] if len(names) == 1 else f"{', '.join(names[:-1])} y {names[-1]}"
    return text[0].upper() + text[1:]
