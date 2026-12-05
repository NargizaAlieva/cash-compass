from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.deps import get_current_user
from app.models.account import Account
from app.models.user import User
from app.repositories.accounts import AccountRepository
from app.repositories.recurring import RecurringRepository
from app.repositories.transactions import TransactionRepository
from app.schemas.account import AccountCreate, AccountOut, AccountsSummary, AccountUpdate

router = APIRouter(prefix="/accounts", tags=["accounts"])


def get_own_account(account_id: int, user: User, db: Session) -> Account:
    """Find the account and make sure it belongs to this user."""
    account = AccountRepository(db).get_own(user.id, account_id)
    if account is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Account not found")
    return account


@router.get("", response_model=AccountsSummary)
def list_accounts(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    accounts = AccountRepository(db).list_own(current_user.id)
    total = sum(account.balance for account in accounts)
    return AccountsSummary(accounts=accounts, total_balance=total)


@router.post("", response_model=AccountOut, status_code=status.HTTP_201_CREATED)
def create_account(
    data: AccountCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    accounts = AccountRepository(db)
    account = accounts.add(Account(user_id=current_user.id, **data.model_dump()))
    accounts.commit()
    return accounts.refresh(account)


@router.put("/{account_id}", response_model=AccountOut)
def update_account(
    account_id: int,
    data: AccountUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    accounts = AccountRepository(db)
    account = get_own_account(account_id, current_user, db)
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(account, field, value)
    accounts.commit()
    return accounts.refresh(account)


@router.delete("/{account_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_account(
    account_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    accounts = AccountRepository(db)
    account = get_own_account(account_id, current_user, db)
    if TransactionRepository(db).uses_account(account.id):
        raise HTTPException(
            status.HTTP_409_CONFLICT, "Account has transactions. Delete them first."
        )
    if RecurringRepository(db).uses_account(account.id):
        raise HTTPException(
            status.HTTP_409_CONFLICT, "Account is used by a regular payment. Delete it first."
        )
    accounts.delete(account)
    accounts.commit()
