from fastapi import APIRouter, Depends, status

from app.models.user import User
from app.providers import get_current_user, recurring_service
from app.schemas.recurring import RecurringIn, RecurringOut, RecurringSummary, RecurringUpdate
from app.services.recurring import RecurringService

router = APIRouter(prefix="/recurring", tags=["recurring payments"])


@router.get("", response_model=RecurringSummary)
def list_payments(
    user: User = Depends(get_current_user),
    service: RecurringService = Depends(recurring_service),
):
    return service.summary(user.id)


@router.post("", response_model=RecurringOut, status_code=status.HTTP_201_CREATED)
def create_payment(
    data: RecurringIn,
    user: User = Depends(get_current_user),
    service: RecurringService = Depends(recurring_service),
):
    return service.create(user.id, data)


@router.put("/{payment_id}", response_model=RecurringOut)
def update_payment(
    payment_id: int,
    data: RecurringUpdate,
    user: User = Depends(get_current_user),
    service: RecurringService = Depends(recurring_service),
):
    return service.update(user.id, payment_id, data)


@router.delete("/{payment_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_payment(
    payment_id: int,
    user: User = Depends(get_current_user),
    service: RecurringService = Depends(recurring_service),
):
    service.delete(user.id, payment_id)
