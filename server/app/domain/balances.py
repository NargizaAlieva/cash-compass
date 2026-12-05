from decimal import Decimal


def balance_changes(
    kind: str, amount: Decimal, account_id: int, to_account_id: int | None, sign: int = 1
) -> dict[int, Decimal]:
    """How a transaction changes balances: {account_id: +/- amount}.

    sign=1 applies the transaction (when it is created),
    sign=-1 reverts it (when it is deleted or before it is changed).
    """
    amount *= sign
    if kind == "income":
        return {account_id: amount}
    if kind == "expense":
        return {account_id: -amount}
    if kind == "transfer":
        return {account_id: -amount, to_account_id: amount}
    raise ValueError(f"Unknown transaction kind: {kind}")
