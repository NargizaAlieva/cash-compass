from typing import Literal

from pydantic import BaseModel, Field

from app.schemas.money import MoneyIn

BudgetLevel = Literal["ok", "warning", "over"]

MONTH_PATTERN = r"^\d{4}-(0[1-9]|1[0-2])$"


class BudgetSet(BaseModel):
    limit_amount: MoneyIn = Field(gt=0, le=1_000_000_000)


class BudgetStatus(BaseModel):
    """One limit and how much of it is already spent this month."""

    category_id: int
    limit_amount: float
    spent: float
    remaining: float
    percent: float
    level: BudgetLevel


class BudgetsOverview(BaseModel):
    month: str
    items: list[BudgetStatus]
    total_limit: float
    total_spent: float
