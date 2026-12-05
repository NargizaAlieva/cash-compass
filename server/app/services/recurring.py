from datetime import date

from sqlalchemy.orm import Session

from app.domain.recurring import due_dates
from app.models.transaction import Transaction
from app.repositories.recurring import RecurringRepository
from app.repositories.transactions import TransactionRepository
from app.services.balances import apply_to_balances


def process_due_payments(db: Session, user_id: int, today: date | None = None) -> int:
    """Create the expenses of all regular payments that are due by today.

    A free server sleeps and has no clock jobs, so instead of a timer this runs
    on every request of the user (see get_current_user). Returns how many
    expenses were created.
    """
    today = today or date.today()
    payments = RecurringRepository(db)
    transactions = TransactionRepository(db)

    created = 0
    for payment in payments.due(user_id, today):
        dates, payment.next_date = due_dates(payment.day_of_month, payment.next_date, today)
        for day in dates:
            transaction = transactions.add(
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
            apply_to_balances(db, transaction)
            created += 1

    if created:
        payments.commit()
    return created


def reserved_before(db: Session, user_id: int, before: date) -> float:
    """Sum of active regular payments that will be charged before [before]."""
    return sum(p.amount for p in RecurringRepository(db).active_before(user_id, before))
