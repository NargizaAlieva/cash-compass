from dataclasses import dataclass
from datetime import date, timedelta


def percent_of(part: float, whole: float) -> float:
    return round(part / whole * 100, 1) if whole else 0.0


def change_percent(current: float, previous: float) -> float | None:
    """+25.0 = 25% more than before; None when there is nothing to compare with."""
    return round((current - previous) / previous * 100, 1) if previous else None


def every_day(per_day: dict[date, float], start: date, end: date) -> list[tuple[date, float]]:
    """Every day of [start, end) with its expense, so charts have no gaps."""
    return [
        (day, per_day.get(day, 0.0))
        for day in (start + timedelta(days=i) for i in range((end - start).days))
    ]


@dataclass(frozen=True)
class Pace:
    avg_daily: float
    forecast: float | None


def spending_pace(
    daily: list[tuple[date, float]], total: float, start: date, end: date, today: date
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
        return Pace(avg_daily=round(avg, 2), forecast=round(avg * days_in_month, 2))
    return Pace(avg_daily=round(total / days_in_month, 2), forecast=None)


def category_changes(
    current: dict[int | None, float], previous: dict[int | None, float]
) -> list[tuple[int | None, float, float, float]]:
    """(category_id, current, previous, change), the biggest change (up or down) first."""
    rows = [
        (cid, current.get(cid, 0.0), previous.get(cid, 0.0),
         current.get(cid, 0.0) - previous.get(cid, 0.0))
        for cid in current.keys() | previous.keys()
    ]
    return sorted(rows, key=lambda row: abs(row[3]), reverse=True)
