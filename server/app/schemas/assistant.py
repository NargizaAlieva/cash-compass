from datetime import date as Date
from typing import Annotated, Literal

from pydantic import BaseModel, Field

from app.domain.assistant import MAX_PHRASE_LENGTH
from app.domain.statement import NOTE_LENGTH

Source = Literal["claude", "rules"]


class PhraseIn(BaseModel):
    text: str = Field(min_length=1, max_length=MAX_PHRASE_LENGTH)


class TransactionSuggestion(BaseModel):
    """A draft for the form. Nothing is saved: the user checks it first."""

    kind: Literal["income", "expense"]
    amount: float | None
    date: Date
    category_id: int | None
    note: str
    source: Source


class MonthAdvice(BaseModel):
    month: str
    summary: str
    tips: list[str]
    source: Source


class CategorizeIn(BaseModel):
    kind: Literal["income", "expense"]
    notes: list[Annotated[str, Field(max_length=NOTE_LENGTH)]] = Field(
        min_length=1, max_length=100
    )


class CategorySuggestions(BaseModel):
    category_ids: list[int | None]
    source: Source
