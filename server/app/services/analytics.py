from datetime import date, timedelta

from sqlalchemy.orm import Session

from app.repositories.transactions import TransactionRepository
from app.schemas.analytics import (
    CategoryAmount,
    CategoryChange,
    DayAmount,
    ImpulseStats,
    MonthAnalytics,
)
from app.services.anomalies import unusual_categories, unusual_purchases
from app.services.months import month_range


def previous_month(month: str) -> str:
    """"2026-01" -> "2025-12"."""
    start, _ = month_range(month)
    return (start - timedelta(days=1)).strftime("%Y-%m")


def percent_of(part: float, whole: float) -> float:
    return round(part / whole * 100, 1) if whole else 0.0


def totals_by_kind(db: Session, user_id: int, month: str) -> dict[str, float]:
    """{"income": ..., "expense": ...}. Transfers are not income or spending."""
    return TransactionRepository(db).totals_by_kind(user_id, *month_range(month))


def expense_by_category(db: Session, user_id: int, month: str) -> dict[int | None, float]:
    return TransactionRepository(db).expense_by_category(user_id, *month_range(month))


def expense_by_day(db: Session, user_id: int, month: str) -> dict[date, float]:
    return TransactionRepository(db).expense_by_day(user_id, *month_range(month))


def impulse_stats(db: Session, user_id: int, month: str, expense: float) -> ImpulseStats:
    amount, count = TransactionRepository(db).impulse_totals(user_id, *month_range(month))
    return ImpulseStats(amount=amount, count=count, percent=percent_of(amount, expense))


def month_analytics(
    db: Session, user_id: int, month: str, today: date | None = None
) -> MonthAnalytics:
    """Everything the Analytics screen needs for one month, in one response."""
    today = today or date.today()
    start, end = month_range(month)

    totals = totals_by_kind(db, user_id, month)
    expense = totals["expense"]

    by_category_raw = expense_by_category(db, user_id, month)
    by_category = sorted(
        (
            CategoryAmount(
                category_id=category_id,
                amount=amount,
                percent=percent_of(amount, expense),
            )
            for category_id, amount in by_category_raw.items()
        ),
        key=lambda item: item.amount,
        reverse=True,
    )

    per_day = expense_by_day(db, user_id, month)
    days_in_month = (end - start).days
    daily = [
        DayAmount(date=day, expense=per_day.get(day, 0.0))
        for day in (start + timedelta(days=i) for i in range(days_in_month))
    ]

    is_current = start <= today < end
    if is_current:
        days_passed = (today - start).days + 1
        spent_so_far = sum(d.expense for d in daily if d.date <= today)
    else:
        days_passed = days_in_month
        spent_so_far = expense
    avg_daily = spent_so_far / days_passed
    forecast = round(avg_daily * days_in_month, 2) if is_current else None

    prev_month = previous_month(month)
    prev_expense = totals_by_kind(db, user_id, prev_month)["expense"]
    change_percent = (
        round((expense - prev_expense) / prev_expense * 100, 1) if prev_expense else None
    )
    prev_by_category = expense_by_category(db, user_id, prev_month)
    category_changes = sorted(
        (
            CategoryChange(
                category_id=category_id,
                current=by_category_raw.get(category_id, 0.0),
                previous=prev_by_category.get(category_id, 0.0),
                change=by_category_raw.get(category_id, 0.0)
                - prev_by_category.get(category_id, 0.0),
            )
            for category_id in by_category_raw.keys() | prev_by_category.keys()
        ),

        key=lambda item: abs(item.change),
        reverse=True,
    )

    months_before = [prev_month]
    for _ in range(2):
        months_before.append(previous_month(months_before[-1]))
    category_history = [expense_by_category(db, user_id, m) for m in months_before]
    anomalies = unusual_purchases(db, user_id, month) + unusual_categories(
        by_category_raw, [m for m in category_history if m]
    )
    anomalies.sort(key=lambda item: item.times, reverse=True)

    return MonthAnalytics(
        month=month,
        income=totals["income"],
        expense=expense,
        net=totals["income"] - expense,
        avg_daily_expense=round(avg_daily, 2),
        forecast_expense=forecast,
        previous_expense=prev_expense,
        expense_change_percent=change_percent,
        by_category=by_category,
        daily=daily,
        category_changes=category_changes,
        impulse=impulse_stats(db, user_id, month, expense),
        anomalies=anomalies[:5],
    )