from datetime import date
from typing import Annotated

from fastapi import APIRouter, Query

from app.common.database import SessionDependency
from app.modules.households.dependencies import HouseholdAccess, resolve_member_id
from app.modules.load.calculation import LoadKind
from app.modules.load.periods import PeriodGranularity
from app.modules.load.schemas import LoadDistributionResponse, MemberLoadBreakdownResponse
from app.modules.load.service import LoadService
from app.modules.routines.scheduler import RoutineScheduler

FIRST_QUERY_DAY = date(2000, 1, 1)
LAST_QUERY_DAY = date(2100, 12, 31)
DayQuery = Annotated[date | None, Query(ge=FIRST_QUERY_DAY, le=LAST_QUERY_DAY)]

router = APIRouter(prefix="/households/{household_id}/load", tags=["Carga"])


@router.get("")
async def get_load_distribution(
    context: HouseholdAccess,
    session: SessionDependency,
    period: PeriodGranularity,
    date: DayQuery = None,
) -> LoadDistributionResponse:
    await RoutineScheduler(session).catch_up(context.household)
    return await LoadService(session).distribution(context, period, date)


@router.get("/members/{user_id}")
async def get_member_load(
    user_id: str,
    context: HouseholdAccess,
    session: SessionDependency,
    period: PeriodGranularity,
    kind: LoadKind,
    date: DayQuery = None,
) -> MemberLoadBreakdownResponse:
    await RoutineScheduler(session).catch_up(context.household)
    return await LoadService(session).member_breakdown(
        context, resolve_member_id(user_id, context), period, date, kind
    )
