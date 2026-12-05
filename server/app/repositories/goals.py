from app.models.goal import Goal
from app.repositories.base import Repository


class GoalRepository(Repository[Goal]):
    model = Goal
