import uuid
from collections.abc import Iterable, Sequence
from datetime import datetime
from enum import StrEnum

from sqlalchemy import Row, and_, literal, or_, select, tuple_, update
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.modules.swaps.models import CancellationReason, SwapRequest, SwapStatus, SwapType
from app.modules.tasks.models import Participation, Task

SwapCursor = tuple[datetime, uuid.UUID]


class SwapDirection(StrEnum):
    INCOMING = "incoming"
    OUTGOING = "outgoing"


class SwapRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    def add(self, request: SwapRequest) -> None:
        self.session.add(request)

    async def get(
        self, household_id: uuid.UUID, request_id: uuid.UUID, *, for_update: bool = False
    ) -> SwapRequest | None:
        statement = select(SwapRequest).where(
            SwapRequest.id == request_id, SwapRequest.household_id == household_id
        )
        if for_update:
            statement = statement.with_for_update()
        return await self.session.scalar(statement)

    async def page(
        self,
        household_id: uuid.UUID,
        user_id: uuid.UUID,
        direction: SwapDirection | None,
        status: SwapStatus | None,
        cursor: SwapCursor | None,
        limit: int,
    ) -> list[SwapRequest]:
        open_handover = and_(
            SwapRequest.type == SwapType.HANDOVER,
            SwapRequest.recipient_id.is_(None),
            SwapRequest.requester_id != user_id,
        )
        incoming = or_(SwapRequest.recipient_id == user_id, open_handover)
        outgoing = SwapRequest.requester_id == user_id
        visible = {
            SwapDirection.INCOMING: incoming,
            SwapDirection.OUTGOING: outgoing,
            None: or_(incoming, outgoing),
        }[direction]
        statement = (
            select(SwapRequest)
            .where(SwapRequest.household_id == household_id, visible)
            .order_by(SwapRequest.created_at.desc(), SwapRequest.id.desc())
            .limit(limit)
        )
        if status is not None:
            statement = statement.where(SwapRequest.status == status)
        if cursor is not None:
            created_at, request_id = cursor
            statement = statement.where(
                tuple_(SwapRequest.created_at, SwapRequest.id)
                < tuple_(literal(created_at, SwapRequest.created_at.type), literal(request_id))
            )
        return list(await self.session.scalars(statement))

    async def participation_task(
        self, household_id: uuid.UUID, participation_id: uuid.UUID
    ) -> Task | None:
        return await self.session.scalar(
            select(Task)
            .join(Participation, Participation.task_id == Task.id)
            .where(
                Participation.id == participation_id,
                Task.household_id == household_id,
                Task.deleted_at.is_(None),
            )
            .options(selectinload(Task.participations))
            .execution_options(populate_existing=True)
        )

    async def tasks(self, task_ids: Iterable[uuid.UUID]) -> dict[uuid.UUID, Task]:
        ids = list(task_ids)
        if not ids:
            return {}
        rows = await self.session.scalars(
            select(Task).where(Task.id.in_(ids)).options(selectinload(Task.participations))
        )
        return {task.id: task for task in rows}

    async def has_pending(self, participation_ids: Iterable[uuid.UUID]) -> bool:
        ids = list(participation_ids)
        found = await self.session.scalar(
            select(SwapRequest.id)
            .where(
                SwapRequest.status == SwapStatus.PENDING,
                or_(
                    SwapRequest.offered_participation_id.in_(ids),
                    SwapRequest.requested_participation_id.in_(ids),
                ),
            )
            .limit(1)
        )
        return found is not None


async def cancel_pending_swaps(
    session: AsyncSession,
    reason: CancellationReason,
    now: datetime,
    *,
    participation_ids: Iterable[uuid.UUID] = (),
    task_ids: Iterable[uuid.UUID] = (),
) -> Sequence[Row[uuid.UUID, uuid.UUID]]:
    participations = list(participation_ids)
    tasks = list(task_ids)
    cancelled = await session.execute(
        update(SwapRequest)
        .where(
            SwapRequest.status == SwapStatus.PENDING,
            or_(
                SwapRequest.offered_participation_id.in_(participations),
                SwapRequest.requested_participation_id.in_(participations),
                SwapRequest.offered_task_id.in_(tasks),
                SwapRequest.requested_task_id.in_(tasks),
            ),
        )
        .values(status=SwapStatus.CANCELLED, cancellation_reason=reason, resolved_at=now)
        .returning(SwapRequest.id, SwapRequest.requester_id)
    )
    return cancelled.all()
