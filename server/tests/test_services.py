"""Services with fake repositories: no database, no HTTP.

The services only know the interfaces in services/ports.py, so a few
lines of fake are enough to check what a use case does.
"""

from datetime import date
from decimal import Decimal
from types import SimpleNamespace

import pytest

from app.domain.errors import Conflict, NotFound, RuleBroken
from app.schemas.transaction import TransactionIn
from app.services.accounts import AccountService
from app.services.transactions import TransactionService


class FakeStore:
    """Keeps items in a dict and remembers whether commit() was called."""

    def __init__(self, *items):
        self.items = {item.id: item for item in items}
        self.committed = False

    def get(self, item_id):
        return self.items.get(item_id)

    def get_own(self, user_id, item_id):
        item = self.items.get(item_id)
        return item if item is not None and item.user_id == user_id else None

    def add(self, item):
        item.id = item.id or max(self.items, default=0) + 1
        self.items[item.id] = item
        return item

    def delete(self, item):
        del self.items[item.id]

    def commit(self):
        self.committed = True

    def refresh(self, item):
        return item


class FakeUsage(FakeStore):
    def __init__(self, used_accounts=()):
        super().__init__()
        self.used_accounts = set(used_accounts)

    def uses_account(self, account_id):
        return account_id in self.used_accounts


def account(id, user_id=1, balance=Decimal("1000")):
    return SimpleNamespace(id=id, user_id=user_id, balance=balance)


def test_an_account_with_transactions_is_not_deleted():
    accounts = FakeStore(account(1))
    service = AccountService(accounts, FakeUsage(used_accounts={1}), FakeUsage())

    with pytest.raises(Conflict):
        service.delete(user_id=1, account_id=1)
    assert 1 in accounts.items and not accounts.committed


def test_another_users_account_is_not_found():
    service = AccountService(FakeStore(account(1, user_id=2)), FakeUsage(), FakeUsage())

    with pytest.raises(NotFound):
        service.delete(user_id=1, account_id=1)


def test_an_expense_lowers_the_balance_and_is_saved_with_it():
    accounts = FakeStore(account(1, balance=Decimal("1000")))
    food = SimpleNamespace(id=1, user_id=1, name="Food", kind="expense")
    transactions = FakeStore()
    service = TransactionService(transactions, accounts, FakeStore(food))

    service.create(
        1,
        TransactionIn(kind="expense", amount=250, account_id=1, category_id=1,
                      date=date(2026, 12, 5)),
    )

    assert accounts.items[1].balance == 750
    assert transactions.committed


def test_an_income_category_cannot_be_used_for_an_expense():
    stipend = SimpleNamespace(id=11, user_id=1, name="Stipend", kind="income")
    service = TransactionService(FakeStore(), FakeStore(account(1)), FakeStore(stipend))

    with pytest.raises(RuleBroken, match="is for income, not expense"):
        service.create(
            1,
            TransactionIn(kind="expense", amount=250, account_id=1, category_id=11,
                          date=date(2026, 12, 5)),
        )
