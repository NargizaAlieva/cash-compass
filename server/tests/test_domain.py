from dataclasses import dataclass
from datetime import date

import pytest

from app.domain.analytics import category_changes, change_percent, every_day, spending_pace
from app.domain.anomalies import most_unusual, unusual_purchases
from app.domain.balances import balance_changes
from app.domain.budgets import level_for, limit_status
from app.domain.goals import average_saving, forecast_goal
from app.domain.months import months_before
from app.domain.recurring import due_dates, next_date_after_change
from app.domain.stipend import daily_allowance


@pytest.mark.parametrize(
    ("kind", "to_account", "expected"),
    [
        ("income", None, {1: 500}),
        ("expense", None, {1: -500}),
        ("transfer", 2, {1: -500, 2: 500}),
    ],
)
def test_balance_changes(kind, to_account, expected):
    assert balance_changes(kind, 500, 1, to_account) == expected
    assert balance_changes(kind, 500, 1, to_account, sign=-1) == {
        k: -v for k, v in expected.items()
    }


def test_unknown_kind_is_a_bug():
    with pytest.raises(ValueError):
        balance_changes("gift", 500, 1, None)


def test_limit_level_uses_the_exact_percent():
    assert level_for(79.99) == "ok"
    assert level_for(80) == "warning"
    assert level_for(100) == "over"
    status = limit_status(category_id=5, limit_amount=2000, spent=4100)
    assert (status.remaining, status.percent, status.level) == (-2100, 205.0, "over")


def test_average_saving_skips_empty_months_and_never_goes_below_zero():
    assert average_saving([(40000, 30000), (0, 0), (40000, 34000)]) == 8000
    assert average_saving([(10000, 30000)]) == 0.0
    assert average_saving([]) == 0.0


def test_goal_forecast():
    laptop = forecast_goal(60000, 15000, 5770, date(2026, 12, 5))
    assert (laptop.months_left, laptop.forecast_date) == (8, date(2027, 8, 1))
    assert laptop.percent == 25.0
    assert forecast_goal(60000, 15000, 0, date(2026, 12, 5)).months_left is None
    assert forecast_goal(1000, 1200, 0, date(2026, 12, 5)).achieved


def test_months_before():
    assert months_before("2026-02", 3) == ["2026-01", "2025-12", "2025-11"]


def test_missed_charges_keep_their_real_dates():
    dates, next_date = due_dates(31, date(2026, 10, 31), today=date(2026, 12, 5))
    assert dates == [date(2026, 10, 31), date(2026, 11, 30)]
    assert next_date == date(2026, 12, 31)


def test_changing_the_day_never_charges_twice_in_one_month():
    assert next_date_after_change(20, date(2027, 1, 1), today=date(2026, 12, 5)) == date(
        2027, 1, 20
    )


def test_stipend_allowance_is_the_same_all_day():
    morning = daily_allowance(40000, 0, 2500, date(2026, 12, 5), date(2026, 12, 25))
    after_lunch = daily_allowance(39650, 350, 2500, date(2026, 12, 5), date(2026, 12, 25))
    assert morning.days_left == 20
    assert morning.daily == after_lunch.daily == 1875.0
    assert after_lunch.left_today == 1525.0


def test_spending_pace_and_forecast_in_the_current_month():
    start, end = date(2026, 12, 1), date(2027, 1, 1)
    daily = every_day({date(2026, 12, 2): 600, date(2026, 12, 4): 900}, start, end)
    assert len(daily) == 31
    pace = spending_pace(daily, 1500, start, end, today=date(2026, 12, 5))
    assert (pace.avg_daily, pace.forecast) == (300.0, 9300.0)
    past = spending_pace(daily, 1500, start, end, today=date(2027, 2, 1))
    assert past.forecast is None


def test_changes_compared_with_the_previous_month():
    assert change_percent(1250, 1000) == 25.0
    assert change_percent(500, 0) is None
    rows = category_changes({1: 3000, 2: 500}, {1: 1000, 3: 4000})
    assert [row[0] for row in rows] == [3, 1, 2]


@dataclass
class FakeExpense:
    id: int
    category_id: int | None
    amount: float
    date: date


def test_unusual_purchase_uses_the_median_of_the_history():
    history = [FakeExpense(i, 3, amount, date(2026, 10, i + 1))
               for i, amount in enumerate([1500, 1700, 1600, 1400, 1500])]
    month = [FakeExpense(10, 3, 6500, date(2026, 11, 5)),
             FakeExpense(11, 3, 1800, date(2026, 11, 6))]

    found = most_unusual(unusual_purchases(history, month))

    assert [(f.transaction_id, f.usual, f.times) for f in found] == [(10, 1500, 4.3)]
