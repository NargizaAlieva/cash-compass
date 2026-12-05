from decimal import ROUND_HALF_UP, Decimal

ZERO = Decimal("0")
CENT = Decimal("0.01")


def to_cents(value: Decimal | int | float | str) -> Decimal:
    """An amount of money with exactly 2 digits after the point.

    10.555 -> 10.56 (half up, like in a shop). A float goes through str(),
    so 0.1 stays 0.1 and does not become 0.1000000000000000055511151231257827.
    """
    return Decimal(str(value)).quantize(CENT, rounding=ROUND_HALF_UP)
