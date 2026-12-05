from datetime import date

from app.domain.stipend import daily_allowance, next_stipend_date
from app.models.user import User
from app.schemas.stipend import StipendAllowance
from app.services.ports import Accounts, RecurringPayments, Transactions


class StipendService:
    def __init__(
        self, accounts: Accounts, transactions: Transactions, payments: RecurringPayments
    ) -> None:
        self.accounts = accounts
        self.transactions = transactions
        self.payments = payments

    def allowance(self, user: User, today: date | None = None) -> StipendAllowance:
        """How much can be spent today to last until the next stipend."""
        today = today or date.today()
        if user.stipend_day is None:
            return StipendAllowance(configured=False)

        next_date = next_stipend_date(user.stipend_day, today)
        balance = self.accounts.total_balance(user.id)
        spent_today = self.transactions.spent_on(user.id, today)
        reserved = sum(p.amount for p in self.payments.active_before(user.id, next_date))
        allowance = daily_allowance(balance, spent_today, reserved, today, next_date)

        return StipendAllowance(
            configured=True,
            stipend_day=user.stipend_day,
            next_stipend_date=next_date,
            days_left=allowance.days_left,
            balance=balance,
            reserved_for_payments=reserved,
            daily_allowance=allowance.daily,
            spent_today=spent_today,
            left_today=allowance.left_today,
        )
