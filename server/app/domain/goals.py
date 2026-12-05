import math
from dataclasses import dataclass
from datetime import date
from decimal import Decimal

from app.domain.money import ZERO
from app.domain.months import add_months


def average_saving(months: list[tuple[Decimal, Decimal]]) -> Decimal:
    """Average of (income - expense) over months given as (income, expense).

    Months without any money moving (before the user started) are skipped,
    and a negative average counts as 0: there is nothing to save from.
    """
    savings = [income - expense for income, expense in months if income or expense]
    if not savings:
        return ZERO
    return max(sum(savings, ZERO) / len(savings), ZERO)


@dataclass(frozen=True)
class GoalForecast:
    percent: Decimal
    achieved: bool
    months_left: int | None
    forecast_date: date | None


def forecast_goal(
    target_amount: Decimal, saved_amount: Decimal, monthly_saving: Decimal, today: date
) -> GoalForecast:
    """When the goal is reached if the user keeps saving [monthly_saving] a month."""
    remaining = max(target_amount - saved_amount, 0)
    achieved = remaining == 0
    if achieved:
        months_left, forecast = 0, today
    elif monthly_saving > 0:
        months_left = math.ceil(remaining / monthly_saving)
        forecast = add_months(today, months_left)
    else:
        months_left, forecast = None, None
    return GoalForecast(
        percent=round(min(saved_amount / target_amount * 100, 100), 1),
        achieved=achieved,
        months_left=months_left,
        forecast_date=forecast,
    )
