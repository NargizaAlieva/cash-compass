from datetime import date

import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from sqlalchemy.pool import StaticPool

import app.models  # noqa: F401 - registers all tables
from app.core.database import Base
from app.models.account import Account
from app.models.category import Category
from app.models.transaction import Transaction
from app.models.user import User
from app.repositories.accounts import AccountRepository
from app.repositories.categories import CategoryRepository
from app.repositories.transactions import TransactionFilter, TransactionRepository
from app.repositories.users import UserRepository


@pytest.fixture
def db():
    engine = create_engine(
        "sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool
    )
    Base.metadata.create_all(bind=engine)
    with Session(engine) as session:
        yield session


@pytest.fixture
def two_users(db):
    users = UserRepository(db)
    aizada = users.add(User(email="aizada@example.com", name="Aizada", password_hash="x"))
    bakyt = users.add(User(email="bakyt@example.com", name="Bakyt", password_hash="x"))
    users.commit()
    return aizada, bakyt


def test_get_own_does_not_return_another_users_row(db, two_users):
    aizada, bakyt = two_users
    accounts = AccountRepository(db)
    card = accounts.add(Account(user_id=aizada.id, name="Card", type="card", balance=100))
    accounts.commit()

    assert accounts.get_own(aizada.id, card.id) is card
    assert accounts.get_own(bakyt.id, card.id) is None


def test_list_and_total_count_only_the_owners_accounts(db, two_users):
    aizada, bakyt = two_users
    accounts = AccountRepository(db)
    accounts.add(Account(user_id=aizada.id, name="Cash", type="cash", balance=3000))
    accounts.add(Account(user_id=aizada.id, name="Card", type="card", balance=35000))
    accounts.add(Account(user_id=bakyt.id, name="Card", type="card", balance=99999))
    accounts.commit()

    assert [a.name for a in accounts.list_own(aizada.id)] == ["Cash", "Card"]
    assert accounts.total_balance(aizada.id) == 38000


def test_category_name_check_ignores_case_and_other_users(db, two_users):
    aizada, bakyt = two_users
    categories = CategoryRepository(db)
    food = categories.add(
        Category(user_id=aizada.id, name="Food", kind="expense", icon="restaurant", color="#EF6C00")
    )
    categories.commit()

    assert categories.name_taken(aizada.id, "expense", "FOOD")
    assert not categories.name_taken(aizada.id, "income", "Food")
    assert not categories.name_taken(bakyt.id, "expense", "Food")
    assert not categories.name_taken(aizada.id, "expense", "Food", exclude_id=food.id)


def test_month_sums_skip_transfers_and_other_users(db, two_users):
    aizada, bakyt = two_users
    accounts = AccountRepository(db)
    card = accounts.add(Account(user_id=aizada.id, name="Card", type="card"))
    cash = accounts.add(Account(user_id=aizada.id, name="Cash", type="cash"))
    other = accounts.add(Account(user_id=bakyt.id, name="Card", type="card"))
    accounts.commit()

    transactions = TransactionRepository(db)
    for user_id, kind, amount, account, day in [
        (aizada.id, "income", 40000, card, date(2026, 12, 1)),
        (aizada.id, "expense", 250, card, date(2026, 12, 3)),
        (aizada.id, "transfer", 5000, card, date(2026, 12, 3)),
        (aizada.id, "expense", 900, card, date(2026, 11, 30)),
        (bakyt.id, "expense", 7777, other, date(2026, 12, 3)),
    ]:
        transactions.add(
            Transaction(
                user_id=user_id,
                kind=kind,
                amount=amount,
                account_id=account.id,
                to_account_id=cash.id if kind == "transfer" else None,
                date=day,
            )
        )
    transactions.commit()

    december = (date(2026, 12, 1), date(2027, 1, 1))
    assert transactions.totals_by_kind(aizada.id, *december) == {
        "income": 40000,
        "expense": 250,
    }
    assert transactions.spent_on(aizada.id, date(2026, 12, 3)) == 250
    found = transactions.search(aizada.id, TransactionFilter(account_id=cash.id))
    assert [t.kind for t in found] == ["transfer"]
    assert transactions.uses_account(cash.id)
