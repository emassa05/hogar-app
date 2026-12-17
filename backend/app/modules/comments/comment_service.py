import uuid
from collections.abc import Iterable

from sqlalchemy.ext.asyncio import AsyncSession

from app.common.clock import utc_now
from app.common.errors import ErrorCode, ForbiddenError, NotFoundError
from app.modules.comments.models import Comment
from app.modules.comments.repository import CommentCursor, CommentRepository
from app.modules.comments.schemas import (
    CommentResponse,
    CommentStatus,
    ModerationResponse,
)
from app.modules.households.dependencies import HouseholdContext
from app.modules.households.schemas import UserReference
from app.modules.tasks.models import Task, TaskEvent, TaskEventType
from app.modules.tasks.repository import TaskRepository
from app.modules.tasks.task_service import task_not_found, user_reference


def comment_not_found() -> NotFoundError:
    return NotFoundError(ErrorCode.COMMENT_NOT_FOUND, "Comment not found.")


class CommentService:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
        self.comments = CommentRepository(session)
        self.tasks = TaskRepository(session)

    async def page(
        self,
        context: HouseholdContext,
        task_id: uuid.UUID,
        cursor: CommentCursor | None,
        limit: int,
    ) -> tuple[list[CommentResponse], CommentCursor | None]:
        task = await self._task(context, task_id)
        comments = await self.comments.page(task.id, cursor, limit + 1)
        next_cursor = None
        if len(comments) > limit:
            comments = comments[:limit]
            next_cursor = (comments[-1].created_at, comments[-1].id)
        return await self._responses(context, comments), next_cursor

    async def create(
        self, context: HouseholdContext, task_id: uuid.UUID, text: str
    ) -> CommentResponse:
        task = await self._task(context, task_id)
        comment = Comment(
            id=uuid.uuid4(),
            task_id=task.id,
            household_id=context.household.id,
            author_id=context.user.id,
            text=text,
            created_at=utc_now(),
        )
        self.comments.add(comment)
        await self.session.flush()
        return await self._response(context, comment)

    async def update(
        self, context: HouseholdContext, task_id: uuid.UUID, comment_id: uuid.UUID, text: str
    ) -> CommentResponse:
        comment = await self._own_comment(context, task_id, comment_id)
        comment.text = text
        comment.edited_at = utc_now()
        await self.session.commit()
        return await self._response(context, comment)

    async def delete(
        self, context: HouseholdContext, task_id: uuid.UUID, comment_id: uuid.UUID
    ) -> None:
        comment = await self._own_comment(context, task_id, comment_id)
        comment.deleted_at = utc_now()
        await self.session.commit()

    async def moderate(
        self,
        context: HouseholdContext,
        task_id: uuid.UUID,
        comment_id: uuid.UUID,
        reason: str,
    ) -> CommentResponse:
        context.require_admin()
        comment = await self._comment(context, task_id, comment_id)
        if comment.moderated_at is None:
            now = utc_now()
            comment.moderated_by = context.user.id
            comment.moderated_at = now
            comment.moderation_reason = reason
            self.tasks.add_event(
                TaskEvent(
                    task_id=comment.task_id,
                    household_id=context.household.id,
                    type=TaskEventType.COMMENT_MODERATED,
                    actor_id=context.user.id,
                    occurred_at=now,
                    data={"comment_id": str(comment.id), "reason": reason},
                )
            )
            await self.session.commit()
        return await self._response(context, comment)

    async def _task(self, context: HouseholdContext, task_id: uuid.UUID) -> Task:
        task = await self.tasks.get(context.household.id, task_id)
        if task is None:
            raise task_not_found()
        return task

    async def _comment(
        self, context: HouseholdContext, task_id: uuid.UUID, comment_id: uuid.UUID
    ) -> Comment:
        task = await self._task(context, task_id)
        comment = await self.comments.get(task.id, comment_id)
        if comment is None:
            raise comment_not_found()
        return comment

    async def _own_comment(
        self, context: HouseholdContext, task_id: uuid.UUID, comment_id: uuid.UUID
    ) -> Comment:
        comment = await self._comment(context, task_id, comment_id)
        if comment.author_id != context.user.id:
            raise ForbiddenError(message="Only the author can change this comment.")
        if comment.moderated_at is not None:
            raise comment_not_found()
        return comment

    async def _response(self, context: HouseholdContext, comment: Comment) -> CommentResponse:
        [response] = await self._responses(context, [comment])
        return response

    async def _responses(
        self, context: HouseholdContext, comments: list[Comment]
    ) -> list[CommentResponse]:
        references = await self._references(
            context,
            {comment.author_id for comment in comments}
            | {comment.moderated_by for comment in comments if comment.moderated_by},
        )
        return [comment_response(comment, references) for comment in comments]

    async def _references(
        self, context: HouseholdContext, user_ids: Iterable[uuid.UUID]
    ) -> dict[uuid.UUID, UserReference]:
        return {
            user.id: user_reference(user, membership)
            for user, membership in await self.tasks.people(context.household.id, user_ids)
        }


def comment_response(
    comment: Comment, references: dict[uuid.UUID, UserReference]
) -> CommentResponse:
    moderated = comment.moderated_at is not None
    moderation = None
    if moderated and comment.moderated_by in references:
        moderation = ModerationResponse(
            moderated_by=references[comment.moderated_by],
            moderated_at=comment.moderated_at,
            reason=comment.moderation_reason or "",
        )
    return CommentResponse(
        id=comment.id,
        author=references[comment.author_id],
        status=CommentStatus.MODERATED if moderated else CommentStatus.VISIBLE,
        text=None if moderated else comment.text,
        photos=[],
        created_at=comment.created_at,
        edited_at=comment.edited_at,
        moderation=moderation,
    )
