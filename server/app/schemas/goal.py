from datetime import date as Date

from pydantic import BaseModel, Field

from app.schemas.money import MoneyIn


class GoalIn(BaseModel):
    name: str = Field(min_length=1, max_length=50)
    target_amount: MoneyIn = Field(gt=0, le=1_000_000_000)
    saved_amount: MoneyIn = Field(default=0, validate_default=True, ge=0, le=1_000_000_000)


class GoalUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=50)
    target_amount: MoneyIn | None = Field(default=None, gt=0, le=1_000_000_000)
    saved_amount: MoneyIn | None = Field(default=None, ge=0, le=1_000_000_000)


class GoalOut(BaseModel):
    id: int
    name: str
    target_amount: float
    saved_amount: float
    percent: float
    achieved: bool
    months_left: int | None
    forecast_date: Date | None


class GoalsOverview(BaseModel):
    monthly_saving: float
    goals: list[GoalOut]
