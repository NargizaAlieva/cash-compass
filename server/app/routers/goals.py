from fastapi import APIRouter, Depends, status

from app.models.user import User
from app.providers import get_current_user, goal_service
from app.schemas.goal import GoalIn, GoalOut, GoalsOverview, GoalUpdate
from app.services.goals import GoalService

router = APIRouter(prefix="/goals", tags=["goals"])


@router.get("", response_model=GoalsOverview)
def list_goals(
    user: User = Depends(get_current_user),
    service: GoalService = Depends(goal_service),
):
    return service.overview(user.id)


@router.post("", response_model=GoalOut, status_code=status.HTTP_201_CREATED)
def create_goal(
    data: GoalIn,
    user: User = Depends(get_current_user),
    service: GoalService = Depends(goal_service),
):
    return service.create(user.id, data)


@router.put("/{goal_id}", response_model=GoalOut)
def update_goal(
    goal_id: int,
    data: GoalUpdate,
    user: User = Depends(get_current_user),
    service: GoalService = Depends(goal_service),
):
    return service.update(user.id, goal_id, data)


@router.delete("/{goal_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_goal(
    goal_id: int,
    user: User = Depends(get_current_user),
    service: GoalService = Depends(goal_service),
):
    service.delete(user.id, goal_id)
