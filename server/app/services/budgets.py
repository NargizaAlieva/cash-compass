from dataclasses import asdict

from app.domain.budgets import limit_status, most_dangerous_first
from app.domain.errors import NotFound, RuleBroken
from app.domain.money import ZERO
from app.domain.months import current_month, month_range
from app.models.budget import Budget
from app.schemas.budget import BudgetsOverview, BudgetSet, BudgetStatus
from app.services.common import found
from app.services.ports import Budgets, Categories, Transactions


class BudgetService:
    def __init__(
        self, budgets: Budgets, categories: Categories, transactions: Transactions
    ) -> None:
        self.budgets = budgets
        self.categories = categories
        self.transactions = transactions

    def overview(self, user_id: int, month: str | None = None) -> BudgetsOverview:
        month = month or current_month()
        spent = self.transactions.expense_by_category(user_id, *month_range(month))
        items = most_dangerous_first(
            [
                limit_status(b.category_id, b.limit_amount, spent.get(b.category_id, ZERO))
                for b in self.budgets.list_own(user_id)
            ]
        )
        return BudgetsOverview(
            month=month,
            items=[BudgetStatus(**asdict(item)) for item in items],
            total_limit=sum(item.limit_amount for item in items),
            total_spent=sum(item.spent for item in items),
        )

    def set_limit(self, user_id: int, category_id: int, data: BudgetSet) -> BudgetsOverview:
        """Create the limit for a category, or change it if it already exists."""
        category = found(self.categories.get_own(user_id, category_id), "Category not found")
        if category.kind != "expense":
            raise RuleBroken("Limits can be set only for expense categories")
        budget = self.budgets.for_category(user_id, category_id)
        if budget is None:
            budget = self.budgets.add(Budget(user_id=user_id, category_id=category_id))
        budget.limit_amount = data.limit_amount
        self.budgets.commit()
        return self.overview(user_id)

    def remove_limit(self, user_id: int, category_id: int) -> None:
        budget = self.budgets.for_category(user_id, category_id)
        if budget is None:
            raise NotFound("Limit not found")
        self.budgets.delete(budget)
        self.budgets.commit()
