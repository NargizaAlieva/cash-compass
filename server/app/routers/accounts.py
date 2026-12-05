from fastapi import APIRouter, Depends, status

from app.models.user import User
from app.providers import account_service, get_current_user
from app.schemas.account import AccountCreate, AccountOut, AccountsSummary, AccountUpdate
from app.services.accounts import AccountService

router = APIRouter(prefix="/accounts", tags=["accounts"])


@router.get("", response_model=AccountsSummary)
def list_accounts(
    user: User = Depends(get_current_user),
    service: AccountService = Depends(account_service),
):
    return service.summary(user.id)


@router.post("", response_model=AccountOut, status_code=status.HTTP_201_CREATED)
def create_account(
    data: AccountCreate,
    user: User = Depends(get_current_user),
    service: AccountService = Depends(account_service),
):
    return service.create(user.id, data)


@router.put("/{account_id}", response_model=AccountOut)
def update_account(
    account_id: int,
    data: AccountUpdate,
    user: User = Depends(get_current_user),
    service: AccountService = Depends(account_service),
):
    return service.update(user.id, account_id, data)


@router.delete("/{account_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_account(
    account_id: int,
    user: User = Depends(get_current_user),
    service: AccountService = Depends(account_service),
):
    service.delete(user.id, account_id)
