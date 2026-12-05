from datetime import date as Date

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.money import MoneyIn


class RecurringIn(BaseModel):
    name: str = Field(min_length=1, max_length=50)
    amount: MoneyIn = Field(gt=0, le=1_000_000_000)
    account_id: int
    category_id: int
    day_of_month: int = Field(ge=1, le=31)


class RecurringUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=50)
    amount: MoneyIn | None = Field(default=None, gt=0, le=1_000_000_000)
    account_id: int | None = None
    category_id: int | None = None
    day_of_month: int | None = Field(default=None, ge=1, le=31)
    is_active: bool | None = None


class RecurringOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    amount: float
    account_id: int
    category_id: int
    day_of_month: int
    next_date: Date
    is_active: bool


class RecurringSummary(BaseModel):
    items: list[RecurringOut]
    monthly_total: float
    yearly_total: float
