from sqlalchemy.orm import Session

from app.domain.balances import balance_changes
from app.models.transaction import Transaction
from app.repositories.accounts import AccountRepository


def apply_to_balances(db: Session, transaction: Transaction, sign: int = 1) -> None:
    """Change account balances because of a transaction (see domain.balances)."""
    accounts = AccountRepository(db)
    changes = balance_changes(
        transaction.kind,
        transaction.amount,
        transaction.account_id,
        transaction.to_account_id,
        sign,
    )
    for account_id, change in changes.items():
        accounts.get(account_id).balance += change
