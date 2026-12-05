from decimal import Decimal, InvalidOperation
from typing import Annotated

from pydantic import BeforeValidator

from app.domain.money import to_cents


def _round_to_cents(value):
    """Round before the limits (gt=0, le=...) are checked, so 0.001 is 0.00 and fails gt=0."""
    if isinstance(value, bool):
        return value
    try:
        return to_cents(value)
    except (InvalidOperation, ValueError, TypeError):
        return value


MoneyIn = Annotated[Decimal, BeforeValidator(_round_to_cents)]
