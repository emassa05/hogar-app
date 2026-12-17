from app.common.schemas import ApiModel
from app.modules.households.schemas import HouseholdSummaryResponse
from app.modules.load.schemas import DateRange, LoadFigures
from app.modules.tasks.schemas import TaskResponse


class MyLoadResponse(ApiModel):
    capacity_percent: int | None
    planned: LoadFigures
    completed: LoadFigures


class DashboardResponse(ApiModel):
    household: HouseholdSummaryResponse
    week: DateRange
    my_load: MyLoadResponse
    overdue: list[TaskResponse]
    today: list[TaskResponse]
    available: list[TaskResponse]
