from dataclasses import dataclass
from datetime import date

from app.domain.months import day_in_month


def next_stipend_date(stipend_day: int, today: date) -> date:
    """The next day the stipend comes. If it is today, the next one is next month."""
    this_month = day_in_month(today.year, today.month, stipend_day)
    if this_month > today:
        return this_month
    year, month = (today.year + 1, 1) if today.month == 12 else (today.year, today.month + 1)
    return day_in_month(year, month, stipend_day)


@dataclass(frozen=True)
class Allowance:
    days_left: int
    daily: float
    left_today: float


def daily_allowance(
    balance: float, spent_today: float, reserved: float, today: date, next_stipend: date
) -> Allowance:
    """How much can be spent per day to last until the next stipend.

    The money of this morning (balance + what was spent today), minus the
    regular payments due before the stipend, is shared equally between the
    days left. Today counts as a day to live; the stipend day itself does not.
    So the daily number stays the same during the day, and "left today"
    goes down with every purchase.
    """
    days_left = (next_stipend - today).days
    daily = max(balance + spent_today - reserved, 0) / days_left
    return Allowance(
        days_left=days_left,
        daily=round(daily, 2),
        left_today=round(daily - spent_today, 2),
    )
