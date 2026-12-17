from fastapi import APIRouter

from app.common.database import SessionDependency
from app.modules.dashboard.schemas import DashboardResponse
from app.modules.dashboard.service import DashboardService
from app.modules.households.dependencies import HouseholdAccess
from app.modules.routines.scheduler import RoutineScheduler

router = APIRouter(prefix="/households/{household_id}/dashboard", tags=["Panel"])


@router.get("")
async def get_dashboard(context: HouseholdAccess, session: SessionDependency) -> DashboardResponse:
    await RoutineScheduler(session).catch_up(context.household)
    return await DashboardService(session).summary(context)
