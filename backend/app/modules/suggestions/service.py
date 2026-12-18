import uuid
from collections.abc import Iterable
from datetime import timedelta

from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import today_in, utc_now
from app.common.errors import ConflictError, ErrorCode, ForbiddenError, NotFoundError
from app.modules.households.dependencies import HouseholdContext, lock_household_context
from app.modules.households.models import Household, Role
from app.modules.households.repository import HouseholdRepository
from app.modules.households.schemas import UserReference
from app.modules.load.calculation import LoadKind, deviation_points, share_percent
from app.modules.load.periods import DateSpan, PeriodGranularity, period_span
from app.modules.load.service import LoadService, of_kind, of_member
from app.modules.notifications.models import NotificationType
from app.modules.notifications.service import NotificationService
from app.modules.suggestions.models import AgreementDecision, Suggestion, SuggestionStatus
from app.modules.suggestions.planner import (
    Balance,
    MemberState,
    Proposal,
    factors_of,
    propose,
    summary_of,
)
from app.modules.suggestions.repository import SuggestionCursor, SuggestionRepository
from app.modules.suggestions.schemas import (
    GenerationStatus,
    SuggestionAgreement,
    SuggestionChange,
    SuggestionFactor,
    SuggestionJustification,
    SuggestionResponse,
)
from app.modules.swaps.repository import SwapRepository
from app.modules.tasks.models import Task, TaskEvent, TaskEventType
from app.modules.tasks.repository import TaskRepository
from app.modules.tasks.task_service import TaskService, find_participation

RECENT_DAYS = 28


def suggestion_not_found() -> NotFoundError:
    return NotFoundError(ErrorCode.SUGGESTION_NOT_FOUND, "Suggestion not found.")


def suggestion_not_pending(suggestion: Suggestion) -> ConflictError:
    return ConflictError(
        ErrorCode.SUGGESTION_NOT_PENDING,
        "Suggestion is no longer pending.",
        details={"status": suggestion.status.value},
    )


def current_week(household: Household) -> DateSpan:
    return period_span(PeriodGranularity.WEEK, today_in(household.timezone))


class SuggestionService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.suggestions = SuggestionRepository(session)
        self.households = HouseholdRepository(session)
        self.load = LoadService(session)
        self.tasks = TaskRepository(session)
        self.notifications = NotificationService(session)

    async def refresh(self, household_id: uuid.UUID) -> None:
        await self.suggestions.lock(household_id)
        household = await self.session.get_one(Household, household_id, populate_existing=True)
        balance = await self._balance(household)
        valid = []
        for suggestion in await self.suggestions.pending(household_id):
            if balance is not None and balance.still_valid(suggestion):
                valid.append(suggestion)
            else:
                await self._mark_obsolete(suggestion)
        await self.session.flush()
        if balance is not None:
            refused = await self.suggestions.refused(household_id)
            for proposal in propose(balance, valid, refused):
                await self._create(household_id, balance, proposal)
        await self.session.commit()

    async def page(
        self,
        context: HouseholdContext,
        statuses: frozenset[SuggestionStatus],
        cursor: SuggestionCursor | None,
        limit: int,
    ) -> tuple[list[SuggestionResponse], SuggestionCursor | None]:
        suggestions = await self.suggestions.page(context.household.id, statuses, cursor, limit + 1)
        next_cursor = None
        if len(suggestions) > limit:
            suggestions = suggestions[:limit]
            next_cursor = (suggestions[-1].created_at, suggestions[-1].id)
        return await self._responses(context, suggestions), next_cursor

    async def generation_status(self, household: Household) -> GenerationStatus:
        if await self.load.capacity_during(household, current_week(household)) is None:
            return GenerationStatus.CAPACITY_NOT_CONFIGURED
        if household.imbalance_threshold_percent is None:
            return GenerationStatus.THRESHOLD_NOT_CONFIGURED
        return GenerationStatus.ACTIVE

    async def get(self, context: HouseholdContext, suggestion_id: uuid.UUID) -> SuggestionResponse:
        return await self._response(context, await self._suggestion(context, suggestion_id))

    async def agree(
        self, context: HouseholdContext, suggestion_id: uuid.UUID, *, accept: bool
    ) -> SuggestionResponse:
        await self.suggestions.lock(context.household.id)
        context = await lock_household_context(context, self.session)
        suggestion = await self._suggestion(context, suggestion_id)
        if context.user.id not in suggestion.involved_ids:
            raise ForbiddenError(message="Only the people involved can answer this suggestion.")
        if suggestion.status is not SuggestionStatus.PENDING_AGREEMENT:
            raise suggestion_not_pending(suggestion)
        await self._ensure_still_valid(context, suggestion)

        decision = AgreementDecision.ACCEPTED if accept else AgreementDecision.DECLINED
        suggestion.decide(context.user.id, decision, utc_now())
        if not accept:
            self._resolve(suggestion, SuggestionStatus.REJECTED, context.user.id)
        elif suggestion.is_agreed:
            suggestion.status = SuggestionStatus.PENDING_APPROVAL
            await self._ask_for_approval(suggestion)
        await self.session.commit()
        return await self._response(context, suggestion)

    async def approve(
        self, context: HouseholdContext, suggestion_id: uuid.UUID
    ) -> SuggestionResponse:
        await self.suggestions.lock(context.household.id)
        task_id = (await self._suggestion(context, suggestion_id)).task_id
        task = await self.tasks.get(context.household.id, task_id, for_update=True)
        context = await lock_household_context(context, self.session)
        context.require_admin()
        suggestion = await self._suggestion(context, suggestion_id)
        if suggestion.status is not SuggestionStatus.PENDING_APPROVAL:
            raise suggestion_not_pending(suggestion)
        await self._ensure_still_valid(context, suggestion)
        if task is None:
            raise suggestion_not_pending(suggestion)

        now = utc_now()
        find_participation(task, suggestion.participation_id).assignee_id = suggestion.to_user_id
        task.updated_at = now
        self.tasks.add_event(
            TaskEvent(
                task_id=task.id,
                household_id=context.household.id,
                type=TaskEventType.ASSIGNED,
                actor_id=context.user.id,
                occurred_at=now,
                data={
                    "suggestion_id": str(suggestion.id),
                    "participation_id": str(suggestion.participation_id),
                    "from_user_id": str(suggestion.from_user_id),
                    "to_user_id": str(suggestion.to_user_id),
                },
            )
        )
        self._resolve(suggestion, SuggestionStatus.APPROVED, context.user.id)
        await self._notify_resolved(
            suggestion, "Sugerencia aprobada", f"«{task.title}» cambió de responsable."
        )
        await self.session.flush()
        return await self._response(context, suggestion)

    async def dismiss(
        self, context: HouseholdContext, suggestion_id: uuid.UUID
    ) -> SuggestionResponse:
        await self.suggestions.lock(context.household.id)
        context = await lock_household_context(context, self.session)
        context.require_admin()
        suggestion = await self._suggestion(context, suggestion_id)
        if not suggestion.is_pending:
            raise suggestion_not_pending(suggestion)
        self._resolve(suggestion, SuggestionStatus.DISMISSED, context.user.id)
        await self._notify_resolved(
            suggestion,
            "Sugerencia descartada",
            f"«{await self._title(suggestion)}» sigue con la misma persona.",
        )
        await self.session.commit()
        return await self._response(context, suggestion)

    async def _ensure_still_valid(self, context: HouseholdContext, suggestion: Suggestion) -> None:
        balance = await self._balance(context.household)
        if balance is None or not balance.still_valid(suggestion):
            await self._mark_obsolete(suggestion)
            await self.session.commit()
            raise suggestion_not_pending(suggestion)

    async def _balance(self, household: Household) -> Balance | None:
        week = current_week(household)
        threshold = household.imbalance_threshold_percent
        capacity = await self.load.capacity_during(household, week)
        if capacity is None or threshold is None:
            return None
        planned = of_kind(await self.load.entries(household, week), LoadKind.PLANNED)
        total_index = sum(entry.load_index for entry in planned)
        today = today_in(household.timezone)
        recent = await self.load.entries(
            household, DateSpan(today - timedelta(days=RECENT_DAYS), today)
        )
        members: dict[uuid.UUID, MemberState] = {}
        for user_id, capacity_percent in capacity.items():
            profile = await self.households.profile_membership(household.id, user_id)
            deviation = deviation_points(
                share_percent(of_member(planned, LoadKind.PLANNED, user_id), total_index),
                capacity_percent,
            )
            if profile is None or deviation is None:
                return None
            membership, user = profile
            members[user_id] = MemberState(
                name=membership.nickname or user.name,
                membership=membership,
                capacity_percent=capacity_percent,
                deviation=deviation,
                recent=of_member(recent, LoadKind.COMPLETED, user_id),
            )
        return Balance(
            timezone=household.timezone,
            now=utc_now(),
            today=today,
            threshold=threshold,
            total_index=total_index,
            members=members,
            planned={entry.participation_id: entry for entry in planned},
            swapping=await self.suggestions.swapping_participations(household.id),
        )

    async def _create(self, household_id: uuid.UUID, balance: Balance, proposal: Proposal) -> None:
        task = proposal.entry.task
        suggestion = Suggestion(
            id=uuid.uuid4(),
            household_id=household_id,
            status=SuggestionStatus.PENDING_AGREEMENT,
            summary=summary_of(balance, proposal),
            factors=factors_of(balance, proposal),
            task_id=task.id,
            participation_id=proposal.entry.participation_id,
            from_user_id=proposal.entry.user_id,
            to_user_id=proposal.to_user_id,
            created_at=utc_now(),
        )
        self.suggestions.add(suggestion)
        receiver = balance.members[proposal.to_user_id].name
        await self._notify(
            suggestion,
            suggestion.involved_ids,
            NotificationType.SUGGESTION_PENDING,
            "Nueva sugerencia de reparto",
            f"Pasar «{task.title}» a {receiver} espera tu respuesta.",
        )

    async def _ask_for_approval(self, suggestion: Suggestion) -> None:
        members = await self.households.active_members(suggestion.household_id)
        await self._notify(
            suggestion,
            [user.id for membership, user in members if membership.role is Role.ADMIN],
            NotificationType.SUGGESTION_PENDING,
            "Sugerencia por aprobar",
            f"El cambio de «{await self._title(suggestion)}» espera tu aprobación.",
        )

    async def _suggestion(self, context: HouseholdContext, suggestion_id: uuid.UUID) -> Suggestion:
        suggestion = await self.suggestions.get(context.household.id, suggestion_id)
        if suggestion is None:
            raise suggestion_not_found()
        return suggestion

    async def _mark_obsolete(self, suggestion: Suggestion) -> None:
        self._resolve(suggestion, SuggestionStatus.OBSOLETE, None)
        await self._notify_resolved(
            suggestion,
            "Sugerencia sin efecto",
            f"La propuesta sobre «{await self._title(suggestion)}» ya no corresponde.",
        )

    @staticmethod
    def _resolve(
        suggestion: Suggestion, status: SuggestionStatus, resolved_by: uuid.UUID | None
    ) -> None:
        suggestion.status = status
        suggestion.resolved_at = utc_now()
        suggestion.resolved_by = resolved_by

    async def _title(self, suggestion: Suggestion) -> str:
        return (await self.session.get_one(Task, suggestion.task_id)).title

    async def _notify_resolved(self, suggestion: Suggestion, title: str, body: str) -> None:
        await self._notify(
            suggestion,
            [user_id for user_id in suggestion.involved_ids if user_id != suggestion.resolved_by],
            NotificationType.SUGGESTION_RESOLVED,
            title,
            body,
        )

    async def _notify(
        self,
        suggestion: Suggestion,
        recipient_ids: Iterable[uuid.UUID],
        notification_type: NotificationType,
        title: str,
        body: str,
    ) -> None:
        await self.notifications.notify(
            list(recipient_ids),
            suggestion.household_id,
            notification_type,
            title,
            body,
            {"suggestion_id": str(suggestion.id)},
        )

    async def _response(
        self, context: HouseholdContext, suggestion: Suggestion
    ) -> SuggestionResponse:
        return (await self._responses(context, [suggestion]))[0]

    async def _responses(
        self, context: HouseholdContext, suggestions: list[Suggestion]
    ) -> list[SuggestionResponse]:
        tasks = await SwapRepository(self.session).tasks(
            {suggestion.task_id for suggestion in suggestions}
        )
        user_ids = {
            user_id
            for suggestion in suggestions
            for user_id in (*suggestion.involved_ids, suggestion.resolved_by)
            if user_id is not None
        }
        references = await TaskService(self.session).references(context, user_ids)
        return [
            suggestion_response(suggestion, tasks[suggestion.task_id], references)
            for suggestion in suggestions
        ]


def suggestion_response(
    suggestion: Suggestion, task: Task, references: dict[uuid.UUID, UserReference]
) -> SuggestionResponse:
    giver = references[suggestion.from_user_id]
    receiver = references[suggestion.to_user_id]
    return SuggestionResponse(
        id=suggestion.id,
        status=suggestion.status,
        justification=SuggestionJustification(
            summary=suggestion.summary,
            factors=[
                SuggestionFactor(
                    code=factor["code"],
                    description=factor["description"],
                    member=references.get(uuid.UUID(factor["user_id"])),
                    value=factor["value"],
                )
                for factor in suggestion.factors
            ],
        ),
        changes=[
            SuggestionChange(
                task_id=task.id,
                participation_id=suggestion.participation_id,
                title=task.title,
                due_date=task.due_date,
                giver=giver,
                receiver=receiver,
            )
        ],
        agreements=[
            SuggestionAgreement(
                member=giver,
                decision=suggestion.from_decision,
                decided_at=suggestion.from_decided_at,
            ),
            SuggestionAgreement(
                member=receiver,
                decision=suggestion.to_decision,
                decided_at=suggestion.to_decided_at,
            ),
        ],
        created_at=suggestion.created_at,
        resolved_at=suggestion.resolved_at,
        resolved_by=references.get(suggestion.resolved_by) if suggestion.resolved_by else None,
    )
