import uuid
from collections.abc import Iterable
from datetime import datetime
from typing import Any

from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import utc_now
from app.common.errors import (
    ConflictError,
    ErrorCode,
    ForbiddenError,
    NotFoundError,
    ValidationFailedError,
)
from app.modules.households.dependencies import HouseholdContext
from app.modules.households.profile_service import is_active
from app.modules.households.repository import HouseholdRepository
from app.modules.households.schemas import UserReference
from app.modules.notifications.models import NotificationType
from app.modules.notifications.service import NotificationService
from app.modules.swaps.models import CancellationReason, SwapRequest, SwapStatus, SwapType
from app.modules.swaps.repository import SwapCursor, SwapDirection, SwapRepository
from app.modules.swaps.schemas import (
    CreateSwapRequest,
    ParticipationReference,
    SwapRequestResponse,
)
from app.modules.tasks.models import Participation, Task, TaskEvent, TaskEventType
from app.modules.tasks.repository import TaskRepository
from app.modules.tasks.task_service import (
    ensure_not_participating,
    find_participation,
    local_moment,
    participation_not_available,
    participation_not_owned,
    restriction_blocks,
    user_reference,
)


def swap_request_not_found() -> NotFoundError:
    return NotFoundError(ErrorCode.SWAP_REQUEST_NOT_FOUND, "Swap request not found.")


def swap_request_not_pending(request: SwapRequest) -> ConflictError:
    return ConflictError(
        ErrorCode.SWAP_REQUEST_NOT_PENDING,
        "Swap request is no longer pending.",
        details={"status": request.status.value},
    )


class SwapService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.swaps = SwapRepository(session)
        self.tasks = TaskRepository(session)
        self.households = HouseholdRepository(session)
        self.notifications = NotificationService(session)

    async def page(
        self,
        context: HouseholdContext,
        direction: SwapDirection | None,
        status: SwapStatus | None,
        cursor: SwapCursor | None,
        limit: int,
    ) -> tuple[list[SwapRequestResponse], SwapCursor | None]:
        requests = await self.swaps.page(
            context.household.id, context.user.id, direction, status, cursor, limit + 1
        )
        next_cursor = None
        if len(requests) > limit:
            requests = requests[:limit]
            next_cursor = (requests[-1].created_at, requests[-1].id)
        return await self._responses(context, requests), next_cursor

    async def get(self, context: HouseholdContext, request_id: uuid.UUID) -> SwapRequestResponse:
        return (await self._responses(context, [await self._request(context, request_id)]))[0]

    async def create(
        self, context: HouseholdContext, payload: CreateSwapRequest
    ) -> SwapRequestResponse:
        offered_task = await self._task_of(context, payload.offered_participation_id)
        offered = find_participation(offered_task, payload.offered_participation_id)
        if offered.assignee_id != context.user.id:
            raise participation_not_owned()
        if offered.completed_at is not None:
            raise participation_not_available()

        requested_task: Task | None = None
        requested: Participation | None = None
        recipient_id = payload.recipient_user_id
        if payload.requested_participation_id is not None:
            requested_task = await self._task_of(context, payload.requested_participation_id)
            requested = find_participation(requested_task, payload.requested_participation_id)
            if (
                requested.assignee_id in (None, context.user.id)
                or requested.completed_at is not None
                or requested_task.id == offered_task.id
            ):
                raise participation_not_available()
            recipient_id = requested.assignee_id
        elif recipient_id is not None:
            await self._ensure_recipient(context, recipient_id)

        involved = [offered.id] + ([requested.id] if requested else [])
        if await self.swaps.has_pending(involved):
            raise ConflictError(message="There is already a pending request on that participation.")

        request = SwapRequest(
            id=uuid.uuid4(),
            household_id=context.household.id,
            type=payload.type,
            status=SwapStatus.PENDING,
            requester_id=context.user.id,
            recipient_id=recipient_id,
            offered_task_id=offered_task.id,
            offered_participation_id=offered.id,
            requested_task_id=requested_task.id if requested_task else None,
            requested_participation_id=requested.id if requested else None,
            message=payload.message,
            created_at=utc_now(),
        )
        self.swaps.add(request)
        await self._notify_request(context, request, offered_task, requested_task)
        await self.session.flush()
        return (await self._responses(context, [request]))[0]

    async def accept(self, context: HouseholdContext, request_id: uuid.UUID) -> SwapRequestResponse:
        request = await self._pending(context, request_id)
        if not self._can_accept(context, request):
            raise ForbiddenError(message="This request is not addressed to you.")

        offered_task = await self._locked_task(context, request.offered_task_id)
        offered = find_participation(offered_task, request.offered_participation_id)
        self._ensure_still_assigned(offered, request.requester_id)
        now = utc_now()

        if (
            request.type is SwapType.SWAP
            and request.requested_task_id is not None
            and request.requested_participation_id is not None
        ):
            requested_task = await self._locked_task(context, request.requested_task_id)
            requested = find_participation(requested_task, request.requested_participation_id)
            self._ensure_still_assigned(requested, context.user.id)
            ensure_not_participating(offered_task, context.user.id)
            ensure_not_participating(requested_task, request.requester_id)
            await self._ensure_not_restricted(context, context.user.id, offered_task)
            await self._ensure_not_restricted(context, request.requester_id, requested_task)
            offered.assignee_id = context.user.id
            requested.assignee_id = request.requester_id
            data: dict[str, Any] = {
                "swap_request_id": str(request.id),
                "offered_participation_id": str(offered.id),
                "requested_participation_id": str(requested.id),
                "from_user_id": str(request.requester_id),
                "to_user_id": str(context.user.id),
            }
            for task in (offered_task, requested_task):
                task.updated_at = now
                self._record(context, task, TaskEventType.SWAPPED, data, now)
        else:
            ensure_not_participating(offered_task, context.user.id)
            await self._ensure_not_restricted(context, context.user.id, offered_task)
            offered.assignee_id = context.user.id
            offered_task.updated_at = now
            self._record(
                context,
                offered_task,
                TaskEventType.HANDED_OVER,
                {
                    "swap_request_id": str(request.id),
                    "participation_id": str(offered.id),
                    "from_user_id": str(request.requester_id),
                    "to_user_id": str(context.user.id),
                },
                now,
            )
            request.recipient_id = context.user.id

        self._resolve(context, request, SwapStatus.ACCEPTED, now)
        name = self._display_name(context)
        await self._notify_resolved(
            context,
            request,
            f"{name} aceptó tu solicitud",
            f"«{offered_task.title}» ahora es de {name}.",
        )
        await self.session.flush()
        return (await self._responses(context, [request]))[0]

    async def decline(
        self, context: HouseholdContext, request_id: uuid.UUID
    ) -> SwapRequestResponse:
        request = await self._pending(context, request_id)
        if request.recipient_id != context.user.id:
            raise ForbiddenError(message="Only the recipient can decline this request.")
        self._resolve(context, request, SwapStatus.DECLINED, utc_now())
        offered_task = (await self.swaps.tasks([request.offered_task_id]))[request.offered_task_id]
        await self._notify_resolved(
            context,
            request,
            f"{self._display_name(context)} rechazó tu solicitud",
            f"«{offered_task.title}» sigue a tu cargo.",
        )
        await self.session.commit()
        return (await self._responses(context, [request]))[0]

    async def cancel(self, context: HouseholdContext, request_id: uuid.UUID) -> SwapRequestResponse:
        request = await self._pending(context, request_id)
        if request.requester_id != context.user.id:
            raise ForbiddenError(message="Only the requester can cancel this request.")
        request.cancellation_reason = CancellationReason.REQUESTER
        self._resolve(context, request, SwapStatus.CANCELLED, utc_now())
        await self.session.commit()
        return (await self._responses(context, [request]))[0]

    async def _notify_request(
        self,
        context: HouseholdContext,
        request: SwapRequest,
        offered_task: Task,
        requested_task: Task | None,
    ) -> None:
        name = self._display_name(context)
        if requested_task is not None:
            title = f"{name} te pide un intercambio"
            body = f"Quiere cambiar «{offered_task.title}» por «{requested_task.title}»."
        else:
            title = f"{name} pide ayuda"
            body = f"Quiere ceder «{offered_task.title}»."
        recipient_ids = (
            [request.recipient_id]
            if request.recipient_id is not None
            else await self._possible_recipients(context, offered_task)
        )
        await self.notifications.notify(
            recipient_ids,
            context.household.id,
            NotificationType.SWAP_REQUEST,
            title,
            body,
            {"swap_request_id": str(request.id)},
        )

    async def _possible_recipients(self, context: HouseholdContext, task: Task) -> list[uuid.UUID]:
        member_ids = [
            user.id for _, user in await self.households.active_members(context.household.id)
        ]
        today = local_moment(context.household.timezone).today
        excluded = {context.user.id} | {
            participation.assignee_id for participation in task.participations
        }
        excluded |= {
            user_id
            for user_id, restriction in await self.tasks.restrictions_of(
                context.household.id, member_ids
            )
            if is_active(restriction, today)
            and restriction_blocks(restriction, task.category_key, task.activity_key)
        }
        return [user_id for user_id in member_ids if user_id not in excluded]

    async def _notify_resolved(
        self, context: HouseholdContext, request: SwapRequest, title: str, body: str
    ) -> None:
        await self.notifications.notify(
            [request.requester_id],
            context.household.id,
            NotificationType.SWAP_RESOLVED,
            title,
            body,
            {"swap_request_id": str(request.id)},
        )

    def _display_name(self, context: HouseholdContext) -> str:
        return context.membership.nickname or context.user.name

    def _can_accept(self, context: HouseholdContext, request: SwapRequest) -> bool:
        if request.recipient_id is not None:
            return request.recipient_id == context.user.id
        return request.requester_id != context.user.id

    def _ensure_still_assigned(self, participation: Participation, user_id: uuid.UUID) -> None:
        if participation.assignee_id != user_id or participation.completed_at is not None:
            raise participation_not_available()

    def _resolve(
        self,
        context: HouseholdContext,
        request: SwapRequest,
        status: SwapStatus,
        now: datetime,
    ) -> None:
        request.status = status
        request.resolved_at = now
        request.resolved_by = context.user.id

    def _record(
        self,
        context: HouseholdContext,
        task: Task,
        event_type: TaskEventType,
        data: dict[str, Any],
        now: datetime,
    ) -> None:
        self.tasks.add_event(
            TaskEvent(
                task_id=task.id,
                household_id=context.household.id,
                type=event_type,
                actor_id=context.user.id,
                occurred_at=now,
                data=data,
            )
        )

    async def _request(
        self, context: HouseholdContext, request_id: uuid.UUID, *, for_update: bool = False
    ) -> SwapRequest:
        request = await self.swaps.get(context.household.id, request_id, for_update=for_update)
        if request is None:
            raise swap_request_not_found()
        return request

    async def _pending(self, context: HouseholdContext, request_id: uuid.UUID) -> SwapRequest:
        request = await self._request(context, request_id, for_update=True)
        if request.status is not SwapStatus.PENDING:
            raise swap_request_not_pending(request)
        return request

    async def _task_of(self, context: HouseholdContext, participation_id: uuid.UUID) -> Task:
        task = await self.swaps.participation_task(context.household.id, participation_id)
        if task is None:
            raise NotFoundError(message="Participation not found.")
        return task

    async def _locked_task(self, context: HouseholdContext, task_id: uuid.UUID) -> Task:
        task = await self.tasks.get(context.household.id, task_id, for_update=True)
        if task is None:
            raise participation_not_available()
        return task

    async def _ensure_recipient(self, context: HouseholdContext, user_id: uuid.UUID) -> None:
        if user_id == context.user.id or not await self.tasks.active_member_ids(
            context.household.id, [user_id]
        ):
            raise ValidationFailedError.single(
                "body.recipient_user_id", "invalid_member", "Choose another household member."
            )

    async def _ensure_not_restricted(
        self, context: HouseholdContext, user_id: uuid.UUID, task: Task
    ) -> None:
        today = local_moment(context.household.timezone).today
        for _, restriction in await self.tasks.restrictions_of(context.household.id, [user_id]):
            if is_active(restriction, today) and restriction_blocks(
                restriction, task.category_key, task.activity_key
            ):
                raise ConflictError(
                    ErrorCode.ASSIGNEE_RESTRICTED,
                    "Assignee has an active restriction on this task.",
                    details={"user_id": str(user_id), "restriction_id": str(restriction.id)},
                )

    async def _responses(
        self, context: HouseholdContext, requests: list[SwapRequest]
    ) -> list[SwapRequestResponse]:
        tasks = await self.swaps.tasks(
            {request.offered_task_id for request in requests}
            | {request.requested_task_id for request in requests if request.requested_task_id}
        )
        people: set[uuid.UUID] = set()
        for request in requests:
            people.update(
                user_id
                for user_id in (request.requester_id, request.recipient_id, request.resolved_by)
                if user_id is not None
            )
        for task in tasks.values():
            people.update(p.assignee_id for p in task.participations if p.assignee_id)
        references = await self._references(context, people)

        def reference(
            task_id: uuid.UUID | None, participation_id: uuid.UUID | None
        ) -> ParticipationReference | None:
            if task_id is None or participation_id is None or task_id not in tasks:
                return None
            task = tasks[task_id]
            participation = find_participation(task, participation_id)
            return ParticipationReference(
                task_id=task.id,
                participation_id=participation.id,
                title=task.title,
                due_date=task.due_date,
                assignee=references.get(participation.assignee_id)
                if participation.assignee_id
                else None,
            )

        responses = []
        for request in requests:
            offered = reference(request.offered_task_id, request.offered_participation_id)
            if offered is None:
                raise swap_request_not_found()
            responses.append(
                SwapRequestResponse(
                    id=request.id,
                    type=request.type,
                    status=request.status,
                    requester=references[request.requester_id],
                    recipient=references.get(request.recipient_id)
                    if request.recipient_id
                    else None,
                    offered=offered,
                    requested=reference(
                        request.requested_task_id, request.requested_participation_id
                    ),
                    message=request.message,
                    cancellation_reason=request.cancellation_reason,
                    created_at=request.created_at,
                    resolved_at=request.resolved_at,
                    resolved_by=references.get(request.resolved_by)
                    if request.resolved_by
                    else None,
                )
            )
        return responses

    async def _references(
        self, context: HouseholdContext, user_ids: Iterable[uuid.UUID]
    ) -> dict[uuid.UUID, UserReference]:
        return {
            user.id: user_reference(user, membership)
            for user, membership in await self.tasks.people(context.household.id, user_ids)
        }
