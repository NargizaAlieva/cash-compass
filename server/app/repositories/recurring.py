from datetime import date

from sqlalchemy import select

from app.models.recurring_payment import RecurringPayment
from app.repositories.base import Repository


class RecurringRepository(Repository[RecurringPayment]):
    model = RecurringPayment

    def list_own(self, user_id: int) -> list[RecurringPayment]:
        """The next charge first."""
        return list(
            self.db.scalars(
                select(RecurringPayment)
                .where(RecurringPayment.user_id == user_id)
                .order_by(RecurringPayment.next_date, RecurringPayment.id)
            )
        )

    def due(self, user_id: int, today: date) -> list[RecurringPayment]:
        """Active payments that should have been charged by today."""
        return list(
            self.db.scalars(
                select(RecurringPayment).where(
                    RecurringPayment.user_id == user_id,
                    RecurringPayment.is_active.is_(True),
                    RecurringPayment.next_date <= today,
                )
            )
        )

    def active_before(self, user_id: int, before: date) -> list[RecurringPayment]:
        """Active payments that will be charged before [before]."""
        return list(
            self.db.scalars(
                select(RecurringPayment).where(
                    RecurringPayment.user_id == user_id,
                    RecurringPayment.is_active.is_(True),
                    RecurringPayment.next_date < before,
                )
            )
        )

    def uses_account(self, account_id: int) -> bool:
        return self._exists(RecurringPayment.account_id == account_id)

    def uses_category(self, category_id: int) -> bool:
        return self._exists(RecurringPayment.category_id == category_id)

    def _exists(self, condition) -> bool:
        return self.db.scalar(select(RecurringPayment.id).where(condition).limit(1)) is not None
