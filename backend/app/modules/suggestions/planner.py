import uuid
from collections.abc import Iterable
from dataclasses import dataclass
from datetime import date, datetime

from app.modules.households.models import Membership
from app.modules.households.profile_service import is_active
from app.modules.load.calculation import LoadEntry, due_moment
from app.modules.routines.scheduler import is_available
from app.modules.suggestions.models import Suggestion
from app.modules.tasks.models import Task
from app.modules.tasks.task_service import restriction_blocks


@dataclass(frozen=True, slots=True)
class MemberState:
    name: str
    membership: Membership
    capacity_percent: int
    deviation: float
    recent: list[LoadEntry]

    @property
    def recent_index(self) -> float:
        return sum(entry.load_index for entry in self.recent)

    def times_done(self, task: Task) -> int:
        return sum(
            entry.task.category_key == task.category_key
            and entry.task.activity_key == task.activity_key
            for entry in self.recent
        )

    def prefers(self, task: Task) -> bool:
        return any(
            preferred.activity_key == task.activity_key
            for preferred in self.membership.preferred_activities
        )


@dataclass(frozen=True, slots=True)
class Balance:
    timezone: str
    now: datetime
    today: date
    threshold: int
    total_index: float
    members: dict[uuid.UUID, MemberState]
    planned: dict[uuid.UUID, LoadEntry]
    swapping: set[uuid.UUID]

    def points(self, entry: LoadEntry) -> float:
        return entry.load_index * 100 / self.total_index

    def is_overloaded(self, user_id: uuid.UUID) -> bool:
        member = self.members.get(user_id)
        return member is not None and member.deviation > self.threshold

    def is_movable(self, entry: LoadEntry) -> bool:
        return (
            entry.task.deleted_at is None
            and due_moment(entry.task, self.timezone) > self.now
            and entry.participation_id not in self.swapping
            and any(
                participation.id == entry.participation_id and participation.completed_at is None
                for participation in entry.task.participations
            )
        )

    def can_receive(self, user_id: uuid.UUID, task: Task) -> bool:
        member = self.members.get(user_id)
        if member is None or member.capacity_percent == 0:
            return False
        if any(participation.assignee_id == user_id for participation in task.participations):
            return False
        if any(
            restriction_blocks(restriction, task.category_key, task.activity_key)
            and (is_active(restriction, self.today) or is_active(restriction, task.due_date))
            for restriction in member.membership.restrictions
        ):
            return False
        return is_available(member.membership, task.due_date, task.due_time)

    def still_valid(self, suggestion: Suggestion) -> bool:
        entry = self.planned.get(suggestion.participation_id)
        return (
            entry is not None
            and entry.user_id == suggestion.from_user_id
            and self.is_overloaded(suggestion.from_user_id)
            and self.is_movable(entry)
            and self.can_receive(suggestion.to_user_id, entry.task)
        )


@dataclass(frozen=True, slots=True)
class Proposal:
    entry: LoadEntry
    to_user_id: uuid.UUID


def propose(
    balance: Balance,
    pending: Iterable[Suggestion],
    refused: set[tuple[uuid.UUID, uuid.UUID]],
) -> list[Proposal]:
    projected = {user_id: member.deviation for user_id, member in balance.members.items()}
    busy_givers: set[uuid.UUID] = set()
    for suggestion in pending:
        points = balance.points(balance.planned[suggestion.participation_id])
        projected[suggestion.from_user_id] -= points
        projected[suggestion.to_user_id] += points
        busy_givers.add(suggestion.from_user_id)

    proposals = []
    for giver_id in sorted(projected, key=lambda user_id: (-projected[user_id], user_id)):
        if (
            giver_id in busy_givers
            or not balance.is_overloaded(giver_id)
            or projected[giver_id] <= balance.threshold
        ):
            continue
        proposal = best_move(balance, projected, giver_id, refused)
        if proposal is None:
            continue
        points = balance.points(proposal.entry)
        projected[giver_id] -= points
        projected[proposal.to_user_id] += points
        proposals.append(proposal)
    return proposals


def best_move(
    balance: Balance,
    projected: dict[uuid.UUID, float],
    giver_id: uuid.UUID,
    refused: set[tuple[uuid.UUID, uuid.UUID]],
) -> Proposal | None:
    options = []
    for entry in balance.planned.values():
        if (
            entry.user_id != giver_id
            or (entry.participation_id, giver_id) in refused
            or not balance.is_movable(entry)
        ):
            continue
        points = balance.points(entry)
        for receiver_id, receiver in balance.members.items():
            reduction = imbalance_reduction(projected[giver_id], projected[receiver_id], points)
            if (
                reduction <= 0
                or projected[receiver_id] + points > balance.threshold
                or not balance.can_receive(receiver_id, entry.task)
            ):
                continue
            rank = (
                not receiver.prefers(entry.task),
                -round(reduction, 6),
                -receiver.times_done(entry.task),
                receiver.recent_index,
                entry.task.due_date,
                entry.participation_id,
                receiver_id,
            )
            options.append((rank, Proposal(entry, receiver_id)))
    return min(options, key=lambda option: option[0])[1] if options else None


def imbalance_reduction(giver: float, receiver: float, points: float) -> float:
    return abs(giver) + abs(receiver) - abs(giver - points) - abs(receiver + points)


def points_label(points: float) -> str:
    label = f"{abs(points):.1f}".removesuffix(".0").replace(".", ",")
    return f"{label} punto" if label == "1" else f"{label} puntos"


def summary_of(balance: Balance, proposal: Proposal) -> str:
    giver = balance.members[proposal.entry.user_id]
    return f"{giver.name} supera su capacidad en {points_label(giver.deviation)} esta semana"


def factors_of(balance: Balance, proposal: Proposal) -> list[dict[str, object]]:
    task = proposal.entry.task
    giver_id, receiver_id = proposal.entry.user_id, proposal.to_user_id
    giver, receiver = balance.members[giver_id], balance.members[receiver_id]
    times_done = receiver.times_done(task)
    load_difference = round(giver.recent_index - receiver.recent_index, 2)

    factors: list[tuple[str, uuid.UUID, str, float | None]] = [
        (
            "over_capacity",
            giver_id,
            f"{giver.name} está {points_label(giver.deviation)} sobre su capacidad esta semana.",
            giver.deviation,
        ),
        (
            "under_capacity",
            receiver_id,
            f"{receiver.name} está {points_label(receiver.deviation)} bajo su capacidad.",
            abs(receiver.deviation),
        ),
    ]
    if receiver.membership.availability_slots:
        description = f"{receiver.name} tiene disponibilidad para esa fecha."
        factors.append(("availability_match", receiver_id, description, None))
    if receiver.prefers(task):
        description = f"{receiver.name} marcó esta tarea como preferida."
        factors.append(("preference_match", receiver_id, description, None))
    if times_done:
        description = f"{receiver.name} ya hizo tareas como esta en las últimas 4 semanas."
        factors.append(("recent_history", receiver_id, description, times_done))
    if load_difference > 0:
        description = (
            f"{receiver.name} acumuló menos carga que {giver.name} en las últimas 4 semanas."
        )
        factors.append(("accumulated_load", receiver_id, description, load_difference))
    return [
        {"code": code, "user_id": str(user_id), "description": description, "value": value}
        for code, user_id, description, value in factors
    ]
