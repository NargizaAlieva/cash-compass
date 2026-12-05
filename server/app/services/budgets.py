from dataclasses import asdict

from sqlalchemy.orm import Session

from app.domain.budgets import limit_status, most_dangerous_first
from app.domain.months import month_range
from app.repositories.budgets import BudgetRepository
from app.repositories.transactions import TransactionRepository
from app.schemas.budget import BudgetsOverview, BudgetStatus


def budgets_overview(db: Session, user_id: int, month: str) -> BudgetsOverview:
    budgets = BudgetRepository(db).list_own(user_id)
    spent = TransactionRepository(db).expense_by_category(user_id, *month_range(month))

    items = most_dangerous_first(
        [
            limit_status(b.category_id, b.limit_amount, spent.get(b.category_id, 0.0))
            for b in budgets
        ]
    )
    return BudgetsOverview(
        month=month,
        items=[BudgetStatus(**asdict(item)) for item in items],
        total_limit=sum(item.limit_amount for item in items),
        total_spent=sum(item.spent for item in items),
    )
