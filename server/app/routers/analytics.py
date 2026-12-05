from fastapi import APIRouter, Depends, Query

from app.models.user import User
from app.providers import analytics_service, get_current_user
from app.schemas.analytics import MonthAnalytics
from app.schemas.budget import MONTH_PATTERN
from app.services.analytics import AnalyticsService

router = APIRouter(prefix="/analytics", tags=["analytics"])


@router.get("/month", response_model=MonthAnalytics)
def get_month_analytics(
    month: str | None = Query(
        default=None,
        pattern=MONTH_PATTERN,
        description="Month like 2026-11. Default: current month",
    ),
    user: User = Depends(get_current_user),
    service: AnalyticsService = Depends(analytics_service),
):
    """Summary, pie chart, daily chart, comparison and impulse stats for a month."""
    return service.month(user.id, month)
