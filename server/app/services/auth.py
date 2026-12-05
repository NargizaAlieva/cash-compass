from app.core.security import create_access_token, hash_password, verify_password
from app.domain.errors import Conflict, InvalidCredentials
from app.models.user import User
from app.schemas.user import LoginRequest, RegisterRequest, UserUpdate
from app.services.default_categories import create_default_categories
from app.services.ports import Categories, Users


class AuthService:
    def __init__(self, users: Users, categories: Categories) -> None:
        self.users = users
        self.categories = categories

    def register(self, data: RegisterRequest) -> str:
        """Create the user with the default categories and return a token."""
        email = data.email.lower()
        if self.users.by_email(email):
            raise Conflict("Email is already registered")
        user = self.users.add(
            User(email=email, name=data.name, password_hash=hash_password(data.password))
        )
        self.users.flush()
        create_default_categories(self.categories, user.id)
        self.users.commit()
        return create_access_token(user.id)

    def login(self, data: LoginRequest) -> str:
        user = self.users.by_email(data.email)
        if user is None or not verify_password(data.password, user.password_hash):
            raise InvalidCredentials("Invalid email or password")
        return create_access_token(user.id)

    def update_me(self, user: User, data: UserUpdate) -> User:
        for field, value in data.model_dump(exclude_unset=True).items():
            setattr(user, field, value)
        self.users.commit()
        return self.users.refresh(user)
