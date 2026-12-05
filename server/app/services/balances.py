from sqlalchemy.orm import Session

from app.models.transaction import Transaction
from app.repositories.accounts import AccountRepository


def apply_to_balances(db: Session, transaction: Transaction, sign: int = 1) -> None:
    """Change account balances because of a transaction.

    sign=1 applies the transaction (when it is created),
    sign=-1 reverts it (when it is deleted or before it is changed).
    """
    accounts = AccountRepository(db)
    amount = transaction.amount * sign
    account = accounts.get(transaction.account_id)

    if transaction.kind == "income":
        account.balance += amount
    elif transaction.kind == "expense":
        account.balance -= amount
    elif transaction.kind == "transfer":
        to_account = accounts.get(transaction.to_account_id)
        account.balance -= amount
        to_account.balance += amount