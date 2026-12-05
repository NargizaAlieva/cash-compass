import datetime as dt

from app.domain.assistant import (
    Advice,
    CategoryOption,
    MonthFacts,
    TransactionGuess,
    advice_by_rules,
    categorize_by_rules,
    guess_by_rules,
)


class RuleBasedAssistant:
    """Works without a key and without the network; always answers."""

    def guess_transaction(
        self, text: str, today: dt.date, categories: list[CategoryOption]
    ) -> TransactionGuess:
        return guess_by_rules(text, today, categories)

    def month_advice(self, facts: MonthFacts) -> Advice:
        return advice_by_rules(facts)

    def categorize(
        self, kind: str, notes: list[str], categories: list[CategoryOption]
    ) -> list[int | None]:
        return categorize_by_rules(notes, kind, categories)
