"""Builds the services for one request: the only place that knows which
repository class fits which interface (like injection_container.dart in
the Flutter app). Routers ask for a service with Depends(...).
"""

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from app.ai.claude import ClaudeAssistant
from app.ai.rules import RuleBasedAssistant
from app.core.config import settings
from app.core.database import get_db
from app.core.security import decode_access_token
from app.domain.assistant import DailyLimit
from app.models.user import User
from app.repositories.accounts import AccountRepository
from app.repositories.budgets import BudgetRepository
from app.repositories.categories import CategoryRepository
from app.repositories.goals import GoalRepository
from app.repositories.recurring import RecurringRepository
from app.repositories.transactions import TransactionRepository
from app.repositories.users import UserRepository
from app.services.accounts import AccountService
from app.services.analytics import AnalyticsService
from app.services.assistant import AssistantService
from app.services.auth import AuthService
from app.services.budgets import BudgetService
from app.services.categories import CategoryService
from app.services.goals import GoalService
from app.services.recurring import RecurringService
from app.services.statement_import import StatementImportService
from app.services.stipend import StipendService
from app.services.transactions import TransactionService

bearer_scheme = HTTPBearer(auto_error=False)

# One client and one daily counter for the whole server.
claude = ClaudeAssistant.with_key(settings.anthropic_api_key) if settings.anthropic_api_key else None
ai_limit = DailyLimit(settings.ai_daily_limit)


def auth_service(db: Session = Depends(get_db)) -> AuthService:
    return AuthService(UserRepository(db), CategoryRepository(db))


def account_service(db: Session = Depends(get_db)) -> AccountService:
    return AccountService(AccountRepository(db), TransactionRepository(db), RecurringRepository(db))


def category_service(db: Session = Depends(get_db)) -> CategoryService:
    return CategoryService(
        CategoryRepository(db),
        TransactionRepository(db),
        RecurringRepository(db),
        BudgetRepository(db),
    )


def transaction_service(db: Session = Depends(get_db)) -> TransactionService:
    return TransactionService(
        TransactionRepository(db), AccountRepository(db), CategoryRepository(db)
    )


def statement_import_service(db: Session = Depends(get_db)) -> StatementImportService:
    return StatementImportService(
        TransactionRepository(db), AccountRepository(db), CategoryRepository(db)
    )


def budget_service(db: Session = Depends(get_db)) -> BudgetService:
    return BudgetService(BudgetRepository(db), CategoryRepository(db), TransactionRepository(db))


def analytics_service(db: Session = Depends(get_db)) -> AnalyticsService:
    return AnalyticsService(TransactionRepository(db))


def stipend_service(db: Session = Depends(get_db)) -> StipendService:
    return StipendService(AccountRepository(db), TransactionRepository(db), RecurringRepository(db))


def recurring_service(db: Session = Depends(get_db)) -> RecurringService:
    return RecurringService(
        RecurringRepository(db),
        TransactionRepository(db),
        AccountRepository(db),
        CategoryRepository(db),
    )


def assistant_service(db: Session = Depends(get_db)) -> AssistantService:
    return AssistantService(
        claude,
        RuleBasedAssistant(),
        ai_limit,
        CategoryRepository(db),
        AnalyticsService(TransactionRepository(db)),
    )


def goal_service(db: Session = Depends(get_db)) -> GoalService:
    return GoalService(GoalRepository(db), TransactionRepository(db))


def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User:
    """Find the user from 'Authorization: Bearer <token>' header or return 401."""
    unauthorized = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Not authenticated",
        headers={"WWW-Authenticate": "Bearer"},
    )
    if credentials is None:
        raise unauthorized

    user_id = decode_access_token(credentials.credentials)
    user = UserRepository(db).get(user_id) if user_id is not None else None
    if user is None:
        raise unauthorized

    recurring_service(db).process_due(user.id)
    return user
