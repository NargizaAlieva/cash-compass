from dataclasses import asdict
from datetime import date, timedelta

from app.domain import analytics as rules
from app.domain.anomalies import (
    HISTORY_DAYS,
    most_unusual,
    unusual_categories,
    unusual_purchases,
)
from app.domain.months import current_month, month_range, months_before, previous_month
from app.schemas.analytics import (
    Anomaly,
    CategoryAmount,
    CategoryChange,
    DayAmount,
    ImpulseStats,
    MonthAnalytics,
)
from app.services.ports import Transactions


class AnalyticsService:
    def __init__(self, transactions: Transactions) -> None:
        self.transactions = transactions

    def month(
        self, user_id: int, month: str | None = None, today: date | None = None
    ) -> MonthAnalytics:
        """Everything the Analytics screen needs for one month, in one response."""
        today = today or date.today()
        month = month or current_month(today)
        transactions = self.transactions
        start, end = month_range(month)

        totals = transactions.totals_by_kind(user_id, start, end)
        expense = totals["expense"]
        by_category = transactions.expense_by_category(user_id, start, end)
        daily = rules.every_day(transactions.expense_by_day(user_id, start, end), start, end)
        pace = rules.spending_pace(daily, expense, start, end, today)

        prev_range = month_range(previous_month(month))
        prev_expense = transactions.totals_by_kind(user_id, *prev_range)["expense"]
        prev_by_category = transactions.expense_by_category(user_id, *prev_range)

        history = [
            transactions.expense_by_category(user_id, *month_range(m))
            for m in months_before(month, 3)
        ]
        anomalies = most_unusual(
            unusual_purchases(
                transactions.expenses(user_id, start - timedelta(days=HISTORY_DAYS), start),
                transactions.expenses(user_id, start, end),
            )
            + unusual_categories(by_category, [m for m in history if m])
        )

        impulse_amount, impulse_count = transactions.impulse_totals(user_id, start, end)

        return MonthAnalytics(
            month=month,
            income=totals["income"],
            expense=expense,
            net=totals["income"] - expense,
            avg_daily_expense=pace.avg_daily,
            forecast_expense=pace.forecast,
            previous_expense=prev_expense,
            expense_change_percent=rules.change_percent(expense, prev_expense),

            by_category=[
                CategoryAmount(
                    category_id=category_id,
                    amount=amount,
                    percent=rules.percent_of(amount, expense),
                )
                for category_id, amount in sorted(
                    by_category.items(), key=lambda item: item[1], reverse=True
                )
            ],
            daily=[DayAmount(date=day, expense=amount) for day, amount in daily],
            category_changes=[
                CategoryChange(category_id=cid, current=cur, previous=prev, change=change)
                for cid, cur, prev, change in rules.category_changes(by_category, prev_by_category)
            ],
            impulse=ImpulseStats(
                amount=impulse_amount,
                count=impulse_count,
                percent=rules.percent_of(impulse_amount, expense),
            ),
            anomalies=[Anomaly(**asdict(found)) for found in anomalies],
        )
