from app.domain.errors import RuleBroken
from app.models.transaction import Transaction
from app.repositories.transactions import TransactionFilter
from app.schemas.transaction import TransactionIn
from app.services.balances import apply_to_balances
from app.services.common import found
from app.services.ports import Accounts, Categories, Transactions


class TransactionService:
    def __init__(
        self, transactions: Transactions, accounts: Accounts, categories: Categories
    ) -> None:
        self.transactions = transactions
        self.accounts = accounts
        self.categories = categories

    def get(self, user_id: int, transaction_id: int) -> Transaction:
        return found(
            self.transactions.get_own(user_id, transaction_id), "Transaction not found"
        )

    def search(self, user_id: int, f: TransactionFilter) -> list[Transaction]:
        return self.transactions.search(user_id, f)

    def _check_references(self, user_id: int, data: TransactionIn) -> None:
        """Accounts and category must belong to the user, category kind must match."""
        found(self.accounts.get_own(user_id, data.account_id), "Account not found")
        if data.to_account_id is not None:
            found(self.accounts.get_own(user_id, data.to_account_id), "Account not found")
        if data.category_id is not None:
            category = found(
                self.categories.get_own(user_id, data.category_id), "Category not found"
            )
            if category.kind != data.kind:
                raise RuleBroken(
                    f"Category '{category.name}' is for {category.kind}, not {data.kind}"
                )

    def create(self, user_id: int, data: TransactionIn) -> Transaction:
        self._check_references(user_id, data)
        transaction = self.transactions.add(Transaction(user_id=user_id, **data.model_dump()))
        apply_to_balances(self.accounts, transaction)
        self.transactions.commit()
        return self.transactions.refresh(transaction)

    def update(self, user_id: int, transaction_id: int, data: TransactionIn) -> Transaction:
        transaction = self.get(user_id, transaction_id)
        self._check_references(user_id, data)
        apply_to_balances(self.accounts, transaction, sign=-1)
        for field, value in data.model_dump().items():
            setattr(transaction, field, value)
        apply_to_balances(self.accounts, transaction)
        self.transactions.commit()
        return self.transactions.refresh(transaction)

    def delete(self, user_id: int, transaction_id: int) -> None:
        transaction = self.get(user_id, transaction_id)
        apply_to_balances(self.accounts, transaction, sign=-1)
        self.transactions.delete(transaction)
        self.transactions.commit()
