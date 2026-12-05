from sqlalchemy.orm import Session

from app.repositories.budgets import BudgetRepository
from app.repositories.transactions import TransactionRepository
from app.schemas.budget import BudgetsOverview, BudgetStatus
from app.services.months import month_range

WARNING_PERCENT = 80


def level_for(percent: float) -> str:
    if percent >= 100:
        return "over"
    if percent >= WARNING_PERCENT:
        return "warning"
    return "ok"


def spent_by_category(db: Session, user_id: int, month: str) -> dict[int, float]:
    """{category_id: sum of expenses} for one month, in one SQL query."""
    return TransactionRepository(db).expense_by_category(user_id, *month_range(month))


def budgets_overview(db: Session, user_id: int, month: str) -> BudgetsOverview:
    budgets = BudgetRepository(db).list_own(user_id)
    spent = spent_by_category(db, user_id, month)

    items = []
    for budget in budgets:
        spent_here = spent.get(budget.category_id, 0.0)
        percent = spent_here / budget.limit_amount * 100
        items.append(
            BudgetStatus(
                category_id=budget.category_id,
                limit_amount=budget.limit_amount,
                spent=spent_here,
                remaining=budget.limit_amount - spent_here,
                percent=round(percent, 1),
                level=level_for(percent),
            )
        )

    items.sort(key=lambda item: item.percent, reverse=True)

    return BudgetsOverview(
        month=month,
        items=items,
        total_limit=sum(item.limit_amount for item in items),
        total_spent=sum(item.spent for item in items),
    )