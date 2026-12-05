from dataclasses import asdict
from datetime import date

from sqlalchemy.orm import Session

from app.domain.goals import average_saving, forecast_goal
from app.domain.months import current_month, month_range, months_before
from app.models.goal import Goal
from app.repositories.transactions import TransactionRepository
from app.schemas.goal import GoalOut


def average_monthly_saving(db: Session, user_id: int, today: date) -> float:
    """Average of (income - expenses) of the last 3 full months."""
    transactions = TransactionRepository(db)
    totals = [
        transactions.totals_by_kind(user_id, *month_range(month))
        for month in months_before(current_month(today), 3)
    ]
    return average_saving([(t["income"], t["expense"]) for t in totals])


def goal_out(goal: Goal, monthly_saving: float, today: date) -> GoalOut:
    forecast = forecast_goal(goal.target_amount, goal.saved_amount, monthly_saving, today)
    return GoalOut(
        id=goal.id,
        name=goal.name,
        target_amount=goal.target_amount,
        saved_amount=goal.saved_amount,
        **asdict(forecast),
    )
