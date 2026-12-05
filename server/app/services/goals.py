from dataclasses import asdict
from datetime import date
from decimal import Decimal

from app.domain.goals import average_saving, forecast_goal
from app.domain.money import to_cents
from app.domain.months import current_month, month_range, months_before
from app.models.goal import Goal
from app.schemas.goal import GoalIn, GoalOut, GoalsOverview, GoalUpdate
from app.services.common import found
from app.services.ports import Goals, Transactions


def goal_out(goal: Goal, monthly_saving: Decimal, today: date) -> GoalOut:
    forecast = forecast_goal(goal.target_amount, goal.saved_amount, monthly_saving, today)
    return GoalOut(
        id=goal.id,
        name=goal.name,
        target_amount=goal.target_amount,
        saved_amount=goal.saved_amount,
        **asdict(forecast),
    )


class GoalService:
    def __init__(self, goals: Goals, transactions: Transactions) -> None:
        self.goals = goals
        self.transactions = transactions

    def average_monthly_saving(self, user_id: int, today: date) -> Decimal:
        """Average of (income - expenses) of the last 3 full months."""
        totals = [
            self.transactions.totals_by_kind(user_id, *month_range(month))
            for month in months_before(current_month(today), 3)
        ]
        return average_saving([(t["income"], t["expense"]) for t in totals])

    def _out(self, user_id: int, goal: Goal) -> GoalOut:
        today = date.today()
        return goal_out(goal, self.average_monthly_saving(user_id, today), today)

    def _get(self, user_id: int, goal_id: int) -> Goal:
        return found(self.goals.get_own(user_id, goal_id), "Goal not found")

    def overview(self, user_id: int) -> GoalsOverview:
        today = date.today()
        saving = self.average_monthly_saving(user_id, today)
        return GoalsOverview(
            monthly_saving=to_cents(saving),
            goals=[goal_out(goal, saving, today) for goal in self.goals.list_own(user_id)],
        )

    def create(self, user_id: int, data: GoalIn) -> GoalOut:
        goal = self.goals.add(Goal(user_id=user_id, **data.model_dump()))
        self.goals.commit()
        return self._out(user_id, self.goals.refresh(goal))

    def update(self, user_id: int, goal_id: int, data: GoalUpdate) -> GoalOut:
        goal = self._get(user_id, goal_id)
        for field, value in data.model_dump(exclude_unset=True).items():
            setattr(goal, field, value)
        self.goals.commit()
        return self._out(user_id, self.goals.refresh(goal))

    def delete(self, user_id: int, goal_id: int) -> None:
        self.goals.delete(self._get(user_id, goal_id))
        self.goals.commit()
