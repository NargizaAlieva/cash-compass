from decimal import Decimal

from sqlalchemy import func, select

from app.domain.money import to_cents
from app.models.account import Account
from app.repositories.base import Repository


class AccountRepository(Repository[Account]):
    model = Account

    def get(self, account_id: int) -> Account | None:
        """Without the owner check: only for balances of an already checked transaction."""
        return self.db.get(Account, account_id)

    def total_balance(self, user_id: int) -> Decimal:
        return to_cents(
            self.db.scalar(
                select(func.coalesce(func.sum(Account.balance), 0)).where(
                    Account.user_id == user_id
                )
            )
        )
