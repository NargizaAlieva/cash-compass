from fastapi import APIRouter, Depends, Query

from app.models.user import User
from app.providers import assistant_service, get_current_user
from app.schemas.budget import MONTH_PATTERN
from app.schemas.assistant import (
    CategorizeIn,
    CategorySuggestions,
    MonthAdvice,
    PhraseIn,
    TransactionSuggestion,
)
from app.services.assistant import AssistantService

router = APIRouter(prefix="/ai", tags=["assistant"])


@router.post("/transaction", response_model=TransactionSuggestion)
def suggest_transaction(
    data: PhraseIn,
    user: User = Depends(get_current_user),
    service: AssistantService = Depends(assistant_service),
):
    """'кофе 180 вчера' -> a transaction draft. Nothing is saved."""
    return service.suggest_transaction(user.id, data.text)


@router.get("/advice", response_model=MonthAdvice)
def month_advice(
    month: str | None = Query(default=None, pattern=MONTH_PATTERN),
    user: User = Depends(get_current_user),
    service: AssistantService = Depends(assistant_service),
):
    """Short advice about a month, from its numbers only (no descriptions)."""
    return service.advise(user.id, month)


@router.post("/categories", response_model=CategorySuggestions)
def suggest_categories(
    data: CategorizeIn,
    user: User = Depends(get_current_user),
    service: AssistantService = Depends(assistant_service),
):
    """Categories for statement lines, in the same order."""
    return service.categorize(user.id, data.kind, data.notes)
