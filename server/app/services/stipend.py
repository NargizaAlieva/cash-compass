from datetime import date

from sqlalchemy.orm import Session

from app.domain.stipend import daily_allowance, next_stipend_date
from app.models.user import User
from app.repositories.accounts import AccountRepository
from app.repositories.transactions import TransactionRepository
from app.schemas.stipend import StipendAllowance
from app.services.recurring import reserved_before


def stipend_allowance(db: Session, user: User, today: date | None = None) -> StipendAllowance:
    today = today or date.today()
    if user.stipend_day is None:
        return StipendAllowance(configured=False)

    next_date = next_stipend_date(user.stipend_day, today)
    balance = AccountRepository(db).total_balance(user.id)
    spent_today = TransactionRepository(db).spent_on(user.id, today)
    reserved = reserved_before(db, user.id, next_date)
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
