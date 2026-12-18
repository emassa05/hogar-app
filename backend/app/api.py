from fastapi import APIRouter, Depends

from app.common.rate_limit import default_rate_limit
from app.modules.auth.router import router as auth_router
from app.modules.catalog.router import router as catalog_router
from app.modules.comments.router import router as comments_router
from app.modules.dashboard.router import router as dashboard_router
from app.modules.health.router import router as health_router
from app.modules.households.capacity_router import router as capacity_router
from app.modules.households.router import (
    households_router,
    invitations_router,
    profiles_router,
    templates_router,
)
from app.modules.load.router import router as load_router
from app.modules.notifications.router import router as notifications_router
from app.modules.notifications.router import settings_router as notification_settings_router
from app.modules.routines.router import router as routines_router
from app.modules.statistics.router import router as statistics_router
from app.modules.suggestions.dependencies import refresh_suggestions_after_change
from app.modules.suggestions.router import router as suggestions_router
from app.modules.swaps.router import router as swaps_router
from app.modules.tasks.router import router as tasks_router
from app.modules.tasks.router import unplanned_router
from app.modules.users.router import router as users_router

changes_load = [Depends(refresh_suggestions_after_change)]

api_router = APIRouter(dependencies=[Depends(default_rate_limit)])
api_router.include_router(health_router)
api_router.include_router(auth_router)
api_router.include_router(users_router)
api_router.include_router(households_router, dependencies=changes_load)
api_router.include_router(invitations_router)
api_router.include_router(profiles_router, dependencies=changes_load)
api_router.include_router(templates_router)
api_router.include_router(catalog_router)
api_router.include_router(tasks_router, dependencies=changes_load)
api_router.include_router(unplanned_router)
api_router.include_router(routines_router, dependencies=changes_load)
api_router.include_router(comments_router)
api_router.include_router(swaps_router, dependencies=changes_load)
api_router.include_router(notifications_router)
api_router.include_router(notification_settings_router)
api_router.include_router(capacity_router, dependencies=changes_load)
api_router.include_router(load_router)
api_router.include_router(dashboard_router)
api_router.include_router(statistics_router)
api_router.include_router(suggestions_router, dependencies=changes_load)
