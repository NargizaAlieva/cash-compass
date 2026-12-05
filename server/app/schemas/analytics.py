from datetime import date as Date

from typing import Literal

from pydantic import BaseModel


class CategoryAmount(BaseModel):
    """How much was spent in one category (for the pie chart)."""

    category_id: int | None
    amount: float
    percent: float


class DayAmount(BaseModel):
    """Expenses of one day (for the line chart and the heatmap)."""

    date: Date
    expense: float


class CategoryChange(BaseModel):
    """This month vs the previous month for one category."""

    category_id: int | None
    current: float
    previous: float
    change: float


class ImpulseStats(BaseModel):
    """"Wanted it" purchases."""

    amount: float
    count: int
    percent: float


class Anomaly(BaseModel):
    """Unusual spending found by the detector (see domain/anomalies.py)."""

    kind: Literal["purchase", "category"]
    category_id: int | None
    transaction_id: int | None = None
    date: Date | None = None
    amount: float
    usual: float
    times: float


class MonthAnalytics(BaseModel):
    month: str
    income: float
    expense: float
    net: float
    avg_daily_expense: float
    forecast_expense: float | None
    previous_expense: float
    expense_change_percent: float | None
    by_category: list[CategoryAmount]
    daily: list[DayAmount]
    category_changes: list[CategoryChange]
    impulse: ImpulseStats
    anomalies: list[Anomaly]