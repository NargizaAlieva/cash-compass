from fastapi import APIRouter, Depends

from app.models.user import User
from app.providers import get_current_user, stipend_service
from app.schemas.stipend import StipendAllowance
from app.services.stipend import StipendService

router = APIRouter(prefix="/stipend", tags=["stipend"])


@router.get("/allowance", response_model=StipendAllowance)
def get_allowance(
    user: User = Depends(get_current_user),
    service: StipendService = Depends(stipend_service),
):
    """How much can be spent today to last until the next stipend.

    The stipend day is set with PUT /auth/me {"stipend_day": 25}.
    """
    return service.allowance(user)
