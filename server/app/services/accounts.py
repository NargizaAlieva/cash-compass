from app.domain.errors import Conflict
from app.models.account import Account
from app.schemas.account import AccountCreate, AccountsSummary, AccountUpdate
from app.services.common import found
from app.services.ports import Accounts, RecurringPayments, Transactions


class AccountService:
    def __init__(
        self, accounts: Accounts, transactions: Transactions, payments: RecurringPayments
    ) -> None:
        self.accounts = accounts
        self.transactions = transactions
        self.payments = payments

    def get(self, user_id: int, account_id: int) -> Account:
        return found(self.accounts.get_own(user_id, account_id), "Account not found")

    def summary(self, user_id: int) -> AccountsSummary:
        accounts = self.accounts.list_own(user_id)
        return AccountsSummary(
            accounts=accounts, total_balance=sum(a.balance for a in accounts)
        )

    def create(self, user_id: int, data: AccountCreate) -> Account:
        account = self.accounts.add(Account(user_id=user_id, **data.model_dump()))
        self.accounts.commit()
        return self.accounts.refresh(account)

    def update(self, user_id: int, account_id: int, data: AccountUpdate) -> Account:
        account = self.get(user_id, account_id)
        for field, value in data.model_dump(exclude_unset=True).items():
            setattr(account, field, value)
        self.accounts.commit()
        return self.accounts.refresh(account)

    def delete(self, user_id: int, account_id: int) -> None:
        account = self.get(user_id, account_id)
        if self.transactions.uses_account(account.id):
            raise Conflict("Account has transactions. Delete them first.")
        if self.payments.uses_account(account.id):
            raise Conflict("Account is used by a regular payment. Delete it first.")
        self.accounts.delete(account)
        self.accounts.commit()
