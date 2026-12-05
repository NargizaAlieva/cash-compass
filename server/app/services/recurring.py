from datetime import date

from app.domain.errors import RuleBroken
from app.domain.recurring import due_dates, first_charge, next_date_after_change
from app.models.recurring_payment import RecurringPayment
from app.models.transaction import Transaction
from app.schemas.recurring import RecurringIn, RecurringSummary, RecurringUpdate
from app.services.balances import apply_to_balances
from app.services.common import found
from app.services.ports import Accounts, Categories, RecurringPayments, Transactions


class RecurringService:
    def __init__(
        self,
        payments: RecurringPayments,
        transactions: Transactions,
        accounts: Accounts,
        categories: Categories,
    ) -> None:
        self.payments = payments
        self.transactions = transactions
        self.accounts = accounts
        self.categories = categories

    def _get(self, user_id: int, payment_id: int) -> RecurringPayment:
        return found(self.payments.get_own(user_id, payment_id), "Regular payment not found")

    def _check_references(self, user_id: int, account_id: int, category_id: int) -> None:
        found(self.accounts.get_own(user_id, account_id), "Account not found")
        category = found(self.categories.get_own(user_id, category_id), "Category not found")
        if category.kind != "expense":
            raise RuleBroken("A regular payment needs an expense category")

    def summary(self, user_id: int) -> RecurringSummary:
        payments = self.payments.list_own(user_id)
        monthly = sum(p.amount for p in payments if p.is_active)
        return RecurringSummary(items=payments, monthly_total=monthly, yearly_total=monthly * 12)

    def create(self, user_id: int, data: RecurringIn) -> RecurringPayment:
        self._check_references(user_id, data.account_id, data.category_id)
        payment = self.payments.add(
            RecurringPayment(
                user_id=user_id,
                next_date=first_charge(data.day_of_month, date.today()),
                **data.model_dump(),
            )
        )
        self.payments.commit()
        return self.payments.refresh(payment)

    def update(self, user_id: int, payment_id: int, data: RecurringUpdate) -> RecurringPayment:
        payment = self._get(user_id, payment_id)
        changes = data.model_dump(exclude_unset=True)
        self._check_references(
            user_id,
            changes.get("account_id", payment.account_id),
            changes.get("category_id", payment.category_id),
        )
        was_paused = not payment.is_active
        for field, value in changes.items():
            setattr(payment, field, value)
        if "day_of_month" in changes or (was_paused and payment.is_active):
            payment.next_date = next_date_after_change(
                payment.day_of_month, payment.next_date, date.today()
            )
        self.payments.commit()
        return self.payments.refresh(payment)

    def delete(self, user_id: int, payment_id: int) -> None:
        payment = self._get(user_id, payment_id)

        self.transactions.detach_from_recurring(payment.id)
        self.payments.delete(payment)
        self.payments.commit()

    def process_due(self, user_id: int, today: date | None = None) -> int:
        """Create the expenses of all regular payments that are due by today.

        A free server sleeps and has no clock jobs, so instead of a timer this
        runs on every request of the user (see providers.get_current_user).
        Returns how many expenses were created.
        """
        today = today or date.today()
        created = 0
        for payment in self.payments.due(user_id, today):
            dates, payment.next_date = due_dates(payment.day_of_month, payment.next_date, today)
            for day in dates:
                transaction = self.transactions.add(
                    Transaction(
                        user_id=user_id,
                        kind="expense",
                        amount=payment.amount,
                        account_id=payment.account_id,
                        category_id=payment.category_id,
                        date=day,
                        note=payment.name,
                        recurring_payment_id=payment.id,
                    )
                )
                apply_to_balances(self.accounts, transaction)
                created += 1
        if created:
            self.payments.commit()
        return created
