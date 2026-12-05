from sqlalchemy import func, select

from app.models.category import Category
from app.repositories.base import Repository


class CategoryRepository(Repository[Category]):
    model = Category

    def list_own(self, user_id: int, kind: str | None = None) -> list[Category]:
        query = select(Category).where(Category.user_id == user_id)
        if kind is not None:
            query = query.where(Category.kind == kind)
        return list(self.db.scalars(query.order_by(Category.id)))

    def name_taken(
        self, user_id: int, kind: str, name: str, exclude_id: int | None = None
    ) -> bool:
        """Is there another category of this kind with this name (any letter case)?"""
        query = select(Category.id).where(
            Category.user_id == user_id,
            Category.kind == kind,
            func.lower(Category.name) == name.lower(),
        )
        if exclude_id is not None:
            query = query.where(Category.id != exclude_id)
        return self.db.scalar(query.limit(1)) is not None
