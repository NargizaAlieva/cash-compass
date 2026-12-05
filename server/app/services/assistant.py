from collections.abc import Callable
from dataclasses import asdict
from datetime import date

from app.domain.assistant import (
    AssistantUnavailable,
    CategoryOption,
    DailyLimit,
    MonthFacts,
)
from app.domain.months import current_month
from app.schemas.assistant import (
    CategorySuggestions,
    MonthAdvice,
    TransactionSuggestion,
)
from app.services.analytics import AnalyticsService
from app.services.ports import Assistant, Categories


class AssistantService:
    """Asks the AI when it is set up and the user has answers left today;
    otherwise, or when the AI fails, the rules answer. Every answer says
    which one it came from."""

    def __init__(
        self,
        ai: Assistant | None,
        rules: Assistant,
        limit: DailyLimit,
        categories: Categories,
        analytics: AnalyticsService,
    ) -> None:
        self.ai = ai
        self.rules = rules
        self.limit = limit
        self.categories = categories
        self.analytics = analytics

    def suggest_transaction(
        self, user_id: int, text: str, today: date | None = None
    ) -> TransactionSuggestion:
        today = today or date.today()
        options = self._options(user_id)
        guess, source = self._answer(
            user_id, today, lambda a: a.guess_transaction(text, today, options)
        )
        return TransactionSuggestion(**asdict(guess), source=source)

    def advise(
        self, user_id: int, month: str | None = None, today: date | None = None
    ) -> MonthAdvice:
        today = today or date.today()
        month = month or current_month(today)
        numbers = self.analytics.month(user_id, month, today)
        names = {c.id: c.name for c in self.categories.list_own(user_id)}
        facts = MonthFacts(
            month=month,
            income=numbers.income,
            expense=numbers.expense,
            previous_expense=numbers.previous_expense,
            forecast_expense=numbers.forecast_expense,
            top_categories=[
                (names.get(c.category_id, "No category"), c.amount)
                for c in numbers.by_category[:5]
            ],
            impulse_amount=numbers.impulse.amount,
            unusual_categories=[
                names.get(a.category_id, "No category")
                for a in numbers.anomalies
                if a.kind == "category"
            ],
        )
        advice, source = self._answer(user_id, today, lambda a: a.month_advice(facts))
        return MonthAdvice(month=month, summary=advice.summary, tips=advice.tips, source=source)

    def categorize(
        self, user_id: int, kind: str, notes: list[str], today: date | None = None
    ) -> CategorySuggestions:
        options = self._options(user_id)
        ids, source = self._answer(
            user_id, today or date.today(), lambda a: a.categorize(kind, notes, options)
        )
        return CategorySuggestions(category_ids=ids, source=source)

    def _answer[T](
        self, user_id: int, today: date, ask: Callable[[Assistant], T]
    ) -> tuple[T, str]:
        if self.ai is not None and self.limit.take(user_id, today):
            try:
                return ask(self.ai), "claude"
            except AssistantUnavailable:
                pass
        return ask(self.rules), "rules"

    def _options(self, user_id: int) -> list[CategoryOption]:
        return [
            CategoryOption(id=c.id, name=c.name, kind=c.kind)
            for c in self.categories.list_own(user_id)
        ]
