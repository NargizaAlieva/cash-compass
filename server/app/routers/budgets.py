from fastapi import APIRouter, Depends, Query, status

from app.models.user import User
from app.providers import budget_service, get_current_user
from app.schemas.budget import MONTH_PATTERN, BudgetsOverview, BudgetSet
from app.services.budgets import BudgetService

router = APIRouter(prefix="/budgets", tags=["budgets"])


@router.get("", response_model=BudgetsOverview)
def get_budgets(
    month: str | None = Query(
        default=None,
        pattern=MONTH_PATTERN,
        description="Month like 2026-11. Default: current month",
    ),
    user: User = Depends(get_current_user),
    service: BudgetService = Depends(budget_service),
):
    return service.overview(user.id, month)


@router.put("/{category_id}", response_model=BudgetsOverview)
def set_budget(
    category_id: int,
    data: BudgetSet,
    user: User = Depends(get_current_user),
    service: BudgetService = Depends(budget_service),
):
    """Create the limit for a category, or change it if it already exists."""
    return service.set_limit(user.id, category_id, data)


@router.delete("/{category_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_budget(
    category_id: int,
    user: User = Depends(get_current_user),
    service: BudgetService = Depends(budget_service),
):
    service.remove_limit(user.id, category_id)
