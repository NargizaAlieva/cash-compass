from dataclasses import dataclass

WARNING_PERCENT = 80


def level_for(percent: float) -> str:
    if percent >= 100:
        return "over"
    if percent >= WARNING_PERCENT:
        return "warning"
    return "ok"


@dataclass(frozen=True)
class LimitStatus:
    category_id: int
    limit_amount: float
    spent: float
    remaining: float
    percent: float
    level: str


def limit_status(category_id: int, limit_amount: float, spent: float) -> LimitStatus:
    percent = spent / limit_amount * 100
    return LimitStatus(
        category_id=category_id,
        limit_amount=limit_amount,
        spent=spent,
        remaining=limit_amount - spent,
        percent=round(percent, 1),
        level=level_for(percent),
    )


def most_dangerous_first(items: list[LimitStatus]) -> list[LimitStatus]:
    return sorted(items, key=lambda item: item.percent, reverse=True)
