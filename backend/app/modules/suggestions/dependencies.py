import logging
import uuid
from collections.abc import AsyncIterator
from http import HTTPMethod

from fastapi import Request

from app.common.database import get_database
from app.modules.suggestions.service import SuggestionService

logger = logging.getLogger(__name__)


async def refresh_suggestions_after_change(request: Request) -> AsyncIterator[None]:
    yield
    household_id = request.path_params.get("household_id")
    if request.method == HTTPMethod.GET or household_id is None:
        return
    try:
        async with get_database().session_factory() as session:
            await SuggestionService(session).refresh(uuid.UUID(str(household_id)))
    except Exception:
        logger.exception("Suggestions refresh failed")
