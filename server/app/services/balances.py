from app.domain.balances import balance_changes
from app.models.transaction import Transaction
from app.services.ports import Accounts


def apply_to_balances(accounts: Accounts, transaction: Transaction, sign: int = 1) -> None:
    """Change account balances because of a transaction (see domain.balances)."""
    changes = balance_changes(
        transaction.kind,
        transaction.amount,
        transaction.account_id,
        transaction.to_account_id,
        sign,
    )
    for account_id, change in changes.items():
        accounts.get(account_id).balance += change
