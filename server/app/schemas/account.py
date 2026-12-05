from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.money import MoneyIn

AccountType = Literal["cash", "card"]


class AccountCreate(BaseModel):
    name: str = Field(min_length=1, max_length=50)
    type: AccountType = "card"

    balance: MoneyIn = Field(default=0, validate_default=True, ge=-1_000_000_000, le=1_000_000_000)


class AccountUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=50)
    type: AccountType | None = None


class AccountOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    type: AccountType
    currency: str
    balance: float


class AccountsSummary(BaseModel):
    accounts: list[AccountOut]
    total_balance: float
