"""Finds unusual spending: a purchase much bigger than usual in its category,
or a category where this month costs much more than in the previous months.

Purchases use the median and MAD (median absolute deviation) instead of the
average and standard deviation: one huge purchase in the history does not
change them much, so the detector is not "spoiled" by earlier outliers.
"""

from dataclasses import dataclass
import datetime as dt
from decimal import Decimal
from statistics import median
from typing import Protocol

from app.domain.money import ZERO, to_cents


HISTORY_DAYS = 120
MIN_HISTORY = 5
MAD_FACTOR = 3
MIN_TIMES = 2
CATEGORY_TIMES = Decimal("1.5")
CATEGORY_MIN_DIFF = 5000


class Expense(Protocol):
    """Anything with these fields, e.g. a transaction from the database."""

    id: int
    category_id: int | None
    amount: Decimal
    date: dt.date


@dataclass(frozen=True)
class UnusualSpending:
    kind: str
    category_id: int | None
    amount: Decimal
    usual: Decimal
    times: Decimal
    transaction_id: int | None = None
    date: dt.date | None = None


def unusual_purchases(history: list[Expense], month: list[Expense]) -> list[UnusualSpending]:
    """Purchases of [month] that are far above the usual purchase of their category."""
    by_category: dict[int | None, list[Decimal]] = {}
    for t in history:
        by_category.setdefault(t.category_id, []).append(t.amount)

    found = []
    for t in month:
        amounts = by_category.get(t.category_id, [])
        if len(amounts) < MIN_HISTORY:
            continue
        usual = median(amounts)
        spread = Decimal("1.4826") * median(abs(a - usual) for a in amounts)
        if t.amount > usual + MAD_FACTOR * spread and t.amount >= MIN_TIMES * usual:
            found.append(
                UnusualSpending(
                    kind="purchase",
                    category_id=t.category_id,
                    transaction_id=t.id,
                    date=t.date,
                    amount=t.amount,
                    usual=usual,
                    times=round(t.amount / usual, 1),
                )
            )
    return found


def unusual_categories(
    current: dict[int | None, Decimal], previous_months: list[dict[int | None, Decimal]]
) -> list[UnusualSpending]:
    """[current] and every item of [previous_months] are {category_id: total}."""
    found = []
    for category_id, amount in current.items():
        usual = sum((m.get(category_id, ZERO) for m in previous_months), ZERO) / max(
            len(previous_months), 1
        )
        if usual > 0 and amount >= CATEGORY_TIMES * usual and amount - usual >= CATEGORY_MIN_DIFF:
            found.append(
                UnusualSpending(
                    kind="category",
                    category_id=category_id,
                    amount=amount,
                    usual=to_cents(usual),
                    times=round(amount / usual, 1),
                )
            )
    return found


def most_unusual(found: list[UnusualSpending], limit: int = 5) -> list[UnusualSpending]:
    return sorted(found, key=lambda item: item.times, reverse=True)[:limit]
