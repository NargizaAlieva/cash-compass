from sqlalchemy import select

from app.models.user import User
from app.repositories.base import Repository


class UserRepository(Repository[User]):
    model = User

    def get(self, user_id: int) -> User | None:
        return self.db.get(User, user_id)

    def by_email(self, email: str) -> User | None:
        """Emails are stored in lower case."""
        return self.db.scalar(select(User).where(User.email == email.lower()))

    def flush(self) -> None:
        """Send the INSERT without committing, so the new user's id is known."""
        self.db.flush()
