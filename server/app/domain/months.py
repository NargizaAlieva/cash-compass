import calendar
from datetime import date, timedelta


def current_month(today: date | None = None) -> str:
    """Today's month as "2026-11"."""
    return (today or date.today()).strftime("%Y-%m")


def month_range(month: str) -> tuple[date, date]:
    """"2026-11" -> (2026-11-01, 2026-12-01). The end date is NOT included."""
    year, number = (int(part) for part in month.split("-"))
    start = date(year, number, 1)
    end = date(year + 1, 1, 1) if number == 12 else date(year, number + 1, 1)
    return start, end


def previous_month(month: str) -> str:
    """"2026-01" -> "2025-12"."""
    start, _ = month_range(month)
    return (start - timedelta(days=1)).strftime("%Y-%m")


def months_before(month: str, count: int) -> list[str]:
    """The [count] months before [month], the nearest first."""
    result = []
    for _ in range(count):
        month = previous_month(month)
        result.append(month)
    return result


def add_months(day: date, months: int) -> date:
    """First day of the month that is [months] after [day]'s month."""
    index = day.year * 12 + (day.month - 1) + months
    return date(index // 12, index % 12 + 1, 1)


def day_in_month(year: int, month: int, day: int) -> date:
    """Day 31 in a 30-day month (or in February) becomes the last day of that month."""
    last_day = calendar.monthrange(year, month)[1]
    return date(year, month, min(day, last_day))


def next_monthly_date(day: int, on_or_after: date) -> date:
    """The first date with this day of the month that is not earlier than [on_or_after]."""
    this_month = day_in_month(on_or_after.year, on_or_after.month, day)
    if this_month >= on_or_after:
        return this_month
    if on_or_after.month == 12:
        return day_in_month(on_or_after.year + 1, 1, day)
    return day_in_month(on_or_after.year, on_or_after.month + 1, day)
