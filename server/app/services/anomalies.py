from datetime import timedelta
from statistics import median

from sqlalchemy.orm import Session

from app.repositories.transactions import TransactionRepository
from app.schemas.analytics import Anomaly
from app.services.months import month_range

HISTORY_DAYS = 120
MIN_HISTORY = 5
MAD_FACTOR = 3
MIN_TIMES = 2
CATEGORY_TIMES = 1.5
CATEGORY_MIN_DIFF = 5000


def unusual_purchases(db: Session, user_id: int, month: str) -> list[Anomaly]:
    transactions = TransactionRepository(db)
    start, end = month_range(month)
    history: dict[int | None, list[float]] = {}
    for t in transactions.expenses(user_id, start - timedelta(days=HISTORY_DAYS), start):
        history.setdefault(t.category_id, []).append(t.amount)

    found = []
    for t in transactions.expenses(user_id, start, end):
        amounts = history.get(t.category_id, [])
        if len(amounts) < MIN_HISTORY:
            continue
        usual = median(amounts)
        spread = 1.4826 * median(abs(a - usual) for a in amounts)
        if t.amount > usual + MAD_FACTOR * spread and t.amount >= MIN_TIMES * usual:
            found.append(Anomaly(
                kind="purchase",
                category_id=t.category_id,
                transaction_id=t.id,
                date=t.date,
                amount=t.amount,
                usual=usual,
                times=round(t.amount / usual, 1),
            ))
    return found


def unusual_categories(
    current: dict[int | None, float], previous_months: list[dict[int | None, float]]
) -> list[Anomaly]:
    """[current] and every item of [previous_months] are {category_id: total}."""
    found = []
    for category_id, amount in current.items():
        usual = sum(m.get(category_id, 0.0) for m in previous_months) / max(len(previous_months), 1)
        if usual > 0 and amount >= CATEGORY_TIMES * usual and amount - usual >= CATEGORY_MIN_DIFF:
            found.append(Anomaly(
                kind="category",
                category_id=category_id,
                amount=amount,
                usual=round(usual, 2),
                times=round(amount / usual, 1),
            ))
    return found
