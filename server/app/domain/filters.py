from dataclasses import dataclass
from datetime import date


@dataclass(frozen=True)
class TransactionFilter:
    """Filters of GET /transactions. None means "do not filter by this"."""

    date_from: date | None = None
    date_to: date | None = None
    kind: str | None = None
    account_id: int | None = None
    category_id: int | None = None
    q: str | None = None
    limit: int = 100
    offset: int = 0
