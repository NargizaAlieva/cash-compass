from datetime import date, timedelta

from app.domain.months import next_monthly_date


def due_dates(day_of_month: int, next_date: date, today: date) -> tuple[list[date], date]:
    """The charges due by today and the next date after them.

    If the user did not open the app for 2 months, both missed charges are
    returned with their real dates.
    """
    dates = []
    while next_date <= today:
        dates.append(next_date)
        next_date = next_monthly_date(day_of_month, next_date + timedelta(days=1))
    return dates, next_date


def first_charge(day_of_month: int, today: date) -> date:
    """This day this month, or next month if it already passed."""
    return next_monthly_date(day_of_month, today)


def next_date_after_change(day_of_month: int, old_next_date: date, today: date) -> date:
    """After a new day of month or a resume: never charge twice in one month.

    If this month was already paid, the next date stays in the month of the
    old next date or later.
    """
    start = max(today, old_next_date.replace(day=1))
    return next_monthly_date(day_of_month, start)

