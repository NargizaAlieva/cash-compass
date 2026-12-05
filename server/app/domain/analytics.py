from dataclasses import dataclass
from datetime import date, timedelta
from decimal import Decimal

from app.domain.money import ZERO, to_cents


def percent_of(part: Decimal, whole: Decimal) -> Decimal:
    return round(part / whole * 100, 1) if whole else ZERO


def change_percent(current: Decimal, previous: Decimal) -> Decimal | None:
    """+25.0 = 25% more than before; None when there is nothing to compare with."""
    return round((current - previous) / previous * 100, 1) if previous else None


def every_day(per_day: dict[date, Decimal], start: date, end: date) -> list[tuple[date, Decimal]]:
    """Every day of [start, end) with its expense, so charts have no gaps."""
    return [
        (day, per_day.get(day, ZERO))
        for day in (start + timedelta(days=i) for i in range((end - start).days))
    ]


@dataclass(frozen=True)
class Pace:
    avg_daily: Decimal
    forecast: Decimal | None


def spending_pace(
    daily: list[tuple[date, Decimal]], total: Decimal, start: date, end: date, today: date
) -> Pace:
    """Average spending per day and, for the current month, the month forecast.

    In the current month only the days that already passed count (and only
    expenses up to today, in case some are dated in the future).
    """
    days_in_month = (end - start).days
    if start <= today < end:
        days_passed = (today - start).days + 1
        spent_so_far = sum(amount for day, amount in daily if day <= today)
        avg = spent_so_far / days_passed
        return Pace(avg_daily=to_cents(avg), forecast=to_cents(avg * days_in_month))
    return Pace(avg_daily=to_cents(total / days_in_month), forecast=None)


def category_changes(
    current: dict[int | None, Decimal], previous: dict[int | None, Decimal]
) -> list[tuple[int | None, Decimal, Decimal, Decimal]]:
    """(category_id, current, previous, change), the biggest change (up or down) first."""
    rows = [
        (cid, current.get(cid, ZERO), previous.get(cid, ZERO),
         current.get(cid, ZERO) - previous.get(cid, ZERO))
        for cid in current.keys() | previous.keys()
    ]
    return sorted(rows, key=lambda row: abs(row[3]), reverse=True)
