from app.domain.errors import Conflict
from app.models.category import Category
from app.schemas.category import CategoryCreate, CategoryUpdate
from app.services.common import found
from app.services.ports import Budgets, Categories, RecurringPayments, Transactions


class CategoryService:
    def __init__(
        self,
        categories: Categories,
        transactions: Transactions,
        payments: RecurringPayments,
        budgets: Budgets,
    ) -> None:
        self.categories = categories
        self.transactions = transactions
        self.payments = payments
        self.budgets = budgets

    def get(self, user_id: int, category_id: int) -> Category:
        return found(self.categories.get_own(user_id, category_id), "Category not found")

    def list(self, user_id: int, kind: str | None = None) -> list[Category]:
        return self.categories.list_own(user_id, kind)

    def _ensure_name_is_free(
        self, user_id: int, kind: str, name: str, exclude_id: int | None = None
    ) -> None:
        """Two categories of the same kind cannot have the same name."""
        if self.categories.name_taken(user_id, kind, name, exclude_id):
            raise Conflict("Category with this name already exists")

    def create(self, user_id: int, data: CategoryCreate) -> Category:
        self._ensure_name_is_free(user_id, data.kind, data.name)
        category = self.categories.add(Category(user_id=user_id, **data.model_dump()))
        self.categories.commit()
        return self.categories.refresh(category)

    def update(self, user_id: int, category_id: int, data: CategoryUpdate) -> Category:
        category = self.get(user_id, category_id)
        if data.name is not None:
            self._ensure_name_is_free(user_id, category.kind, data.name, category.id)
        for field, value in data.model_dump(exclude_unset=True).items():
            setattr(category, field, value)
        self.categories.commit()
        return self.categories.refresh(category)

    def delete(self, user_id: int, category_id: int) -> None:
        category = self.get(user_id, category_id)
        if self.transactions.uses_category(category.id):
            raise Conflict("Category is used by transactions. Delete them first.")
        if self.payments.uses_category(category.id):
            raise Conflict("Category is used by a regular payment. Delete it first.")
        self.budgets.delete_for_category(category.id)
        self.categories.delete(category)
        self.categories.commit()
