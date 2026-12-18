import uuid
from datetime import datetime
from zoneinfo import ZoneInfo

from sqlalchemy import Row, or_, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.notifications.models import NotificationType
from app.modules.notifications.service import NotificationService
from app.modules.swaps.models import CancellationReason, SwapRequest, SwapStatus
from app.modules.tasks.models import Participation, Task, TaskEvent, TaskEventType
from app.modules.tasks.repository import LocalMoment, overdue_condition

MEMBER_LEFT_REASON = "member_left"


class MemberExit:
    def __init__(
        self,
        session: AsyncSession,
        household_id: uuid.UUID,
        member_id: uuid.UUID,
        member_name: str,
        actor_id: uuid.UUID,
        timezone: str,
        now: datetime,
    ) -> None:
        self.session = session
        self.household_id = household_id
        self.member_id = member_id
        self.member_name = member_name
        self.actor_id = actor_id
        self.now = now
        local = now.astimezone(ZoneInfo(timezone))
        self.local_now = LocalMoment(
            today=local.date(), time_of_day=local.time().replace(tzinfo=None)
        )

    async def hand_back_work(self) -> None:
        await self._release_pending_participations()
        await self._cancel_pending_swaps()

    async def _release_pending_participations(self) -> None:
        rows = await self.session.execute(
            select(Task, Participation)
            .join(Participation, Participation.task_id == Task.id)
            .where(
                Task.household_id == self.household_id,
                Task.deleted_at.is_(None),
                Participation.assignee_id == self.member_id,
                Participation.completed_at.is_(None),
                ~overdue_condition(self.local_now),
            )
            .order_by(Task.id)
            .with_for_update(of=[Task, Participation])
        )
        for task, participation in rows:
            participation.assignee_id = None
            task.updated_at = self.now
            self.session.add(
                TaskEvent(
                    task_id=task.id,
                    household_id=self.household_id,
                    type=TaskEventType.RELEASED,
                    actor_id=self.actor_id,
                    occurred_at=self.now,
                    data={
                        "participation_id": str(participation.id),
                        "from_user_id": str(self.member_id),
                        "reason": MEMBER_LEFT_REASON,
                    },
                )
            )

    async def _cancel_pending_swaps(self) -> None:
        cancelled = await self.session.execute(
            update(SwapRequest)
            .where(
                SwapRequest.household_id == self.household_id,
                SwapRequest.status == SwapStatus.PENDING,
                or_(
                    SwapRequest.requester_id == self.member_id,
                    SwapRequest.recipient_id == self.member_id,
                ),
            )
            .values(
                status=SwapStatus.CANCELLED,
                cancellation_reason=CancellationReason.MEMBER_LEFT,
                resolved_at=self.now,
            )
            .returning(SwapRequest.id, SwapRequest.requester_id, SwapRequest.recipient_id)
        )
        for row in cancelled.all():
            await self._notify_counterpart(row)

    async def _notify_counterpart(self, row: Row[uuid.UUID, uuid.UUID, uuid.UUID | None]) -> None:
        swap_request_id, requester_id, recipient_id = row
        if requester_id == self.member_id:
            if recipient_id is None:
                return
            counterpart_id, title = recipient_id, "Se canceló un intercambio"
        else:
            counterpart_id, title = requester_id, "Tu solicitud se canceló"
        await NotificationService(self.session).notify(
            [counterpart_id],
            self.household_id,
            NotificationType.SWAP_RESOLVED,
            title,
            f"{self.member_name} ya no está en el hogar.",
            {"swap_request_id": str(swap_request_id)},
        )
