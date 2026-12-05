from sqlalchemy import delete, select

from app.models.budget import Budget
from app.repositories.base import Repository


class BudgetRepository(Repository[Budget]):
    model = Budget

    def for_category(self, user_id: int, category_id: int) -> Budget | None:
        return self.db.scalar(
            select(Budget).where(Budget.user_id == user_id, Budget.category_id == category_id)
        )

    def delete_for_category(self, category_id: int) -> None:
        """The limit of a deleted category is not needed anymore."""
        self.db.execute(delete(Budget).where(Budget.category_id == category_id))
