import uuid
from collections.abc import Iterable, Iterator
from dataclasses import dataclass
from datetime import date, datetime
from enum import StrEnum
from statistics import fmean
from zoneinfo import ZoneInfo

from app.modules.load.schemas import LoadFigures
from app.modules.tasks.models import Participation, Task, TaskOrigin
from app.modules.tasks.repository import END_OF_DAY

FORMULA_VERSION = "1"


class LoadKind(StrEnum):
    PLANNED = "planned"
    COMPLETED = "completed"


@dataclass(frozen=True, slots=True)
class LoadEntry:
    task: Task
    participation_id: uuid.UUID
    user_id: uuid.UUID
    kind: LoadKind
    day: date
    minutes: float
    share: float

    @property
    def load_index(self) -> float:
        return self.minutes * (self.task.effort + self.task.mental_load) / 2 * self.share


def due_moment(task: Task, timezone: str) -> datetime:
    return datetime.combine(task.due_date, task.due_time or END_OF_DAY, tzinfo=ZoneInfo(timezone))


def survives_deletion(task: Task, participation: Participation, timezone: str) -> bool:
    return (
        task.deleted_at is None
        or participation.completed_at is not None
        or due_moment(task, timezone) < task.deleted_at
    )


def completion_day(task: Task, completed_at: datetime, timezone: str) -> date:
    return task.performed_on or completed_at.astimezone(ZoneInfo(timezone)).date()


def load_entries(tasks: Iterable[Task], timezone: str) -> Iterator[LoadEntry]:
    for task in tasks:
        durations = [
            participation.actual_duration_minutes
            for participation in task.participations
            if participation.actual_duration_minutes is not None
        ]
        reference_minutes = fmean(durations) if durations else task.estimated_duration_minutes
        share = 1 / len(task.participations)
        for participation in task.participations:
            if participation.assignee_id is None or not survives_deletion(
                task, participation, timezone
            ):
                continue
            if task.origin is not TaskOrigin.UNPLANNED:
                yield LoadEntry(
                    task=task,
                    participation_id=participation.id,
                    user_id=participation.assignee_id,
                    kind=LoadKind.PLANNED,
                    day=task.due_date,
                    minutes=task.estimated_duration_minutes,
                    share=share,
                )
            if participation.completed_at is not None:
                yield LoadEntry(
                    task=task,
                    participation_id=participation.id,
                    user_id=participation.assignee_id,
                    kind=LoadKind.COMPLETED,
                    day=completion_day(task, participation.completed_at, timezone),
                    minutes=reference_minutes,
                    share=share,
                )


def load_figures(entries: Iterable[LoadEntry]) -> LoadFigures:
    counted = list(entries)
    return LoadFigures(
        task_count=len({entry.task.routine_id or entry.task.id for entry in counted}),
        occurrence_count=len({entry.task.id for entry in counted}),
        duration_minutes=round(sum(entry.minutes * entry.share for entry in counted)),
        effort_points=round(sum(entry.task.effort * entry.share for entry in counted)),
        mental_load_points=round(sum(entry.task.mental_load * entry.share for entry in counted)),
        load_index=round(sum(entry.load_index for entry in counted), 2),
    )


def share_percent(entries: Iterable[LoadEntry], total_index: float) -> float | None:
    if total_index == 0:
        return None
    return round(sum(entry.load_index for entry in entries) * 100 / total_index, 1)


def deviation_points(share: float | None, capacity_percent: int | None) -> float | None:
    if share is None or capacity_percent is None:
        return None
    return round(share - capacity_percent, 1)


def is_imbalanced(deviation: float | None, threshold: int | None) -> bool | None:
    if deviation is None or threshold is None:
        return None
    return abs(deviation) > threshold
