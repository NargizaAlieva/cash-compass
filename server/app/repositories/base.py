from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import Base


class Repository[M: Base]:
    """Queries that every table owned by a user needs.

    All repositories of one request share the same session, so `commit()`
    saves everything that was changed in this request together.
    """

    model: type[M]

    def __init__(self, db: Session) -> None:
        self.db = db

    def get_own(self, user_id: int, item_id: int) -> M | None:
        """The row with this id, or None if it does not exist or is not this user's."""
        return self.db.scalar(
            select(self.model).where(self.model.id == item_id, self.model.user_id == user_id)
        )

    def list_own(self, user_id: int) -> list[M]:
        return list(
            self.db.scalars(
                select(self.model).where(self.model.user_id == user_id).order_by(self.model.id)
            )
        )

    def add(self, item: M) -> M:
        self.db.add(item)
        return item

    def delete(self, item: M) -> None:
        self.db.delete(item)

    def commit(self) -> None:
        self.db.commit()

    def refresh(self, item: M) -> M:
        """Reload the row after commit (id, server defaults)."""
        self.db.refresh(item)
        return item
