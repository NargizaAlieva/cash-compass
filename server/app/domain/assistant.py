"""The assistant: what it is asked, what it answers, and the plain rules that
answer when the AI cannot (no key, an error, the daily limit).

The AI never saves anything. It only suggests: a transaction draft that the
user checks in the form, tips that the user reads, categories that the user
can change before the import.
"""

import datetime as dt
import re
from collections import defaultdict
from dataclasses import dataclass, field
from decimal import Decimal

from app.domain.statement import parse_amount, parse_date, suggest_category

MAX_PHRASE_LENGTH = 200

INCOME_WORDS = ("стипенд", "зарплат", "получил", "перевели", "salary", "stipend", "income", "got ")
YESTERDAY = ("вчера", "yesterday", "кечээ")
DAY_BEFORE = ("позавчера",)


class AssistantUnavailable(Exception):
    """The AI did not answer (network, limit of the provider, refusal).
    The rules answer instead; the user is not shown this error."""


@dataclass(frozen=True)
class CategoryOption:
    id: int
    name: str
    kind: str


@dataclass(frozen=True)
class TransactionGuess:
    kind: str
    amount: Decimal | None
    date: dt.date
    category_id: int | None
    note: str


@dataclass(frozen=True)
class MonthFacts:
    """Only numbers and category names: no descriptions of purchases."""

    month: str
    income: Decimal
    expense: Decimal
    previous_expense: Decimal
    forecast_expense: Decimal | None
    top_categories: list[tuple[str, Decimal]]
    impulse_amount: Decimal
    unusual_categories: list[str] = field(default_factory=list)


@dataclass(frozen=True)
class Advice:
    summary: str
    tips: list[str]


class DailyLimit:
    """How many AI answers a user gets a day. Kept in memory: a restart of
    the server starts the count again, which is fine for a cost guard."""

    def __init__(self, per_day: int) -> None:
        self.per_day = per_day
        self._used: dict[tuple[int, dt.date], int] = defaultdict(int)

    def take(self, user_id: int, day: dt.date) -> bool:
        key = (user_id, day)
        if self._used[key] >= self.per_day:
            return False
        self._used[key] += 1
        return True


def guess_by_rules(
    text: str, today: dt.date, categories: list[CategoryOption]
) -> TransactionGuess:
    """'кофе 180 вчера' -> expense of 180 yesterday in Food."""
    lowered = text.lower()
    kind = "income" if any(word in lowered for word in INCOME_WORDS) else "expense"

    note = text
    written = re.search(r"\b\d{1,2}[./]\d{1,2}[./]\d{2,4}\b", text)
    if written:
        note = note.replace(written.group(), " ")
        date = parse_date(written.group()) or today
    elif any(word in lowered for word in DAY_BEFORE):
        date = today - dt.timedelta(days=2)
    elif any(word in lowered for word in YESTERDAY):
        date = today - dt.timedelta(days=1)
    else:
        date = today

    amount = None
    number = re.search(r"\d{1,3}(?:[  ]\d{3})+(?:[.,]\d{1,2})?|\d+(?:[.,]\d{1,2})?", note)
    if number:
        amount = parse_amount(number.group()) or None
        note = note.replace(number.group(), " ")
    for word in (*DAY_BEFORE, *YESTERDAY, "сом", "som"):
        note = re.sub(rf"\b{word}\b", " ", note, flags=re.IGNORECASE)

    names = {c.name.lower(): c.id for c in categories if c.kind == kind}
    return TransactionGuess(
        kind=kind,
        amount=amount,
        date=date,
        category_id=suggest_category(text, {}, names),
        note=" ".join(note.split())[:MAX_PHRASE_LENGTH],
    )


def advice_by_rules(facts: MonthFacts) -> Advice:
    tips = []
    if facts.top_categories:
        name, amount = facts.top_categories[0]
        share = round(amount / facts.expense * 100) if facts.expense else 0
        tips.append(f"Most of the money went to {name}: {share}% of all spending.")
    if facts.previous_expense and facts.expense > facts.previous_expense:
        tips.append("You spend more than last month: look at the categories that grew.")
    if facts.forecast_expense and facts.income and facts.forecast_expense > facts.income:
        tips.append("At this pace the month costs more than you earned: slow down a little.")
    if facts.impulse_amount:
        tips.append(f"Impulse purchases took {facts.impulse_amount:.0f} som this month.")
    for name in facts.unusual_categories[:2]:
        tips.append(f"{name} is much higher than usual this month.")
    if not tips:
        tips.append("Add a few transactions: the advice uses this month's numbers.")
    return Advice(
        summary=f"In {facts.month} you spent {facts.expense:.0f} som "
        f"and got {facts.income:.0f} som.",
        tips=tips,
    )


def categorize_by_rules(
    notes: list[str], kind: str, categories: list[CategoryOption]
) -> list[int | None]:
    names = {c.name.lower(): c.id for c in categories if c.kind == kind}
    return [suggest_category(note, {}, names) for note in notes]
