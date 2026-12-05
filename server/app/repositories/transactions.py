from datetime import date
from decimal import Decimal

from sqlalchemy import func, or_, select, update

from app.domain.filters import TransactionFilter
from app.domain.money import ZERO, to_cents
from app.models.transaction import Transaction
from app.repositories.base import Repository


class TransactionRepository(Repository[Transaction]):
    """Transactions and the sums that analytics, budgets and the stipend need.

    Periods are [start, end): the end date is not included.
    """

    model = Transaction

    def search(self, user_id: int, f: TransactionFilter) -> list[Transaction]:
        query = select(Transaction).where(Transaction.user_id == user_id)
        if f.date_from is not None:
            query = query.where(Transaction.date >= f.date_from)
        if f.date_to is not None:
            query = query.where(Transaction.date <= f.date_to)
        if f.kind is not None:
            query = query.where(Transaction.kind == f.kind)
        if f.account_id is not None:

            query = query.where(
                or_(
                    Transaction.account_id == f.account_id,
                    Transaction.to_account_id == f.account_id,
                )
            )
        if f.category_id is not None:
            query = query.where(Transaction.category_id == f.category_id)
        if f.q:
            query = query.where(Transaction.note.ilike(f"%{f.q}%"))

        query = query.order_by(Transaction.date.desc(), Transaction.id.desc())
        return list(self.db.scalars(query.limit(f.limit).offset(f.offset)))

    def _between(self, user_id: int, start: date, end: date):
        return (
            Transaction.user_id == user_id,
            Transaction.date >= start,
            Transaction.date < end,
        )

    def totals_by_kind(self, user_id: int, start: date, end: date) -> dict[str, Decimal]:
        """{"income": ..., "expense": ...}. Transfers are not income or spending."""
        rows = self.db.execute(
            select(Transaction.kind, func.sum(Transaction.amount))
            .where(*self._between(user_id, start, end), Transaction.kind != "transfer")
            .group_by(Transaction.kind)
        ).all()
        totals = {"income": ZERO, "expense": ZERO}
        totals.update({kind: to_cents(amount) for kind, amount in rows})
        return totals

    def expense_by_category(
        self, user_id: int, start: date, end: date
    ) -> dict[int | None, Decimal]:
        rows = self.db.execute(
            select(Transaction.category_id, func.sum(Transaction.amount))
            .where(*self._between(user_id, start, end), Transaction.kind == "expense")
            .group_by(Transaction.category_id)
        ).all()
        return {category_id: to_cents(amount) for category_id, amount in rows}

    def expense_by_day(self, user_id: int, start: date, end: date) -> dict[date, Decimal]:
        rows = self.db.execute(
            select(Transaction.date, func.sum(Transaction.amount))
            .where(*self._between(user_id, start, end), Transaction.kind == "expense")
            .group_by(Transaction.date)
        ).all()
        return {day: to_cents(amount) for day, amount in rows}

    def impulse_totals(self, user_id: int, start: date, end: date) -> tuple[Decimal, int]:
        """(sum, count) of expenses marked as impulse purchases."""
        amount, count = self.db.execute(
            select(func.coalesce(func.sum(Transaction.amount), 0), func.count()).where(
                *self._between(user_id, start, end),
                Transaction.kind == "expense",
                Transaction.is_impulsive.is_(True),
            )
        ).one()
        return to_cents(amount), count

    def expenses(self, user_id: int, start: date, end: date) -> list[Transaction]:
        return list(
            self.db.scalars(
                select(Transaction).where(
                    *self._between(user_id, start, end), Transaction.kind == "expense"
                )
            )
        )

    def spent_on(self, user_id: int, day: date) -> Decimal:
        return to_cents(
            self.db.scalar(
                select(func.coalesce(func.sum(Transaction.amount), 0)).where(
                    Transaction.user_id == user_id,
                    Transaction.kind == "expense",
                    Transaction.date == day,
                )
            )
        )

    def categorized_notes(self, user_id: int) -> list[tuple[str, str, int]]:
        """(kind, note, category_id) of every income and expense with a note, oldest first."""
        rows = self.db.execute(
            select(Transaction.kind, Transaction.note, Transaction.category_id)
            .where(
                Transaction.user_id == user_id,
                Transaction.category_id.is_not(None),
                Transaction.note != "",
            )
            .order_by(Transaction.date, Transaction.id)
        ).all()
        return [tuple(row) for row in rows]

    def keys_on_account(
        self, user_id: int, account_id: int, start: date, end: date
    ) -> list[tuple[date, Decimal, str]]:
        """(date, amount, kind) of the income and expenses of an account, end included."""
        rows = self.db.execute(
            select(Transaction.date, Transaction.amount, Transaction.kind).where(
                Transaction.user_id == user_id,
                Transaction.account_id == account_id,
                Transaction.kind != "transfer",
                Transaction.date >= start,
                Transaction.date <= end,
            )
        ).all()
        return [(day, to_cents(amount), kind) for day, amount, kind in rows]

    def uses_account(self, account_id: int) -> bool:
        return self._exists(
            or_(Transaction.account_id == account_id, Transaction.to_account_id == account_id)
        )

    def uses_category(self, category_id: int) -> bool:
        return self._exists(Transaction.category_id == category_id)

    def detach_from_recurring(self, payment_id: int) -> None:
        """Expenses created by a deleted regular payment stay in the history."""
        self.db.execute(
            update(Transaction)
            .where(Transaction.recurring_payment_id == payment_id)
            .values(recurring_payment_id=None)
        )

    def _exists(self, condition) -> bool:
        return self.db.scalar(select(Transaction.id).where(condition).limit(1)) is not None
