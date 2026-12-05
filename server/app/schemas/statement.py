from datetime import date as Date
from typing import Literal

from pydantic import BaseModel, Field

from app.domain.statement import MAX_LINES, NOTE_LENGTH
from app.schemas.money import MoneyIn

LineKind = Literal["income", "expense"]


class StatementRowOut(BaseModel):
    date: Date
    amount: float
    kind: LineKind
    note: str
    category_id: int | None
    duplicate: bool


class StatementPreview(BaseModel):
    """What the file holds. Nothing is saved yet."""

    account_id: int
    rows: list[StatementRowOut]
    skipped: int


class ImportRow(BaseModel):
    date: Date
    amount: MoneyIn = Field(gt=0, le=1_000_000_000)
    kind: LineKind
    note: str = Field(default="", max_length=NOTE_LENGTH)
    category_id: int


class ImportIn(BaseModel):
    """The rows the user checked and wants to save."""

    account_id: int
    rows: list[ImportRow] = Field(min_length=1, max_length=MAX_LINES)


class ImportResult(BaseModel):
    created: int
