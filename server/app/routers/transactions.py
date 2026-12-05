from datetime import date

from fastapi import APIRouter, Depends, Query, status

from app.models.user import User
from app.providers import get_current_user, transaction_service
from app.repositories.transactions import TransactionFilter
from app.schemas.transaction import TransactionIn, TransactionKind, TransactionOut
from app.services.transactions import TransactionService

router = APIRouter(prefix="/transactions", tags=["transactions"])


@router.get("", response_model=list[TransactionOut])
def list_transactions(
    date_from: date | None = None,
    date_to: date | None = None,
    kind: TransactionKind | None = None,
    account_id: int | None = None,
    category_id: int | None = None,
    q: str | None = Query(default=None, description="Search in the note"),
    limit: int = Query(default=100, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
    user: User = Depends(get_current_user),
    service: TransactionService = Depends(transaction_service),
):
    return service.search(
        user.id,
        TransactionFilter(
            date_from=date_from,
            date_to=date_to,
            kind=kind,
            account_id=account_id,
            category_id=category_id,
            q=q,
            limit=limit,
            offset=offset,
        ),
    )


@router.get("/{transaction_id}", response_model=TransactionOut)
def read_transaction(
    transaction_id: int,
    user: User = Depends(get_current_user),
    service: TransactionService = Depends(transaction_service),
):
    return service.get(user.id, transaction_id)


@router.post("", response_model=TransactionOut, status_code=status.HTTP_201_CREATED)
def create_transaction(
    data: TransactionIn,
    user: User = Depends(get_current_user),
    service: TransactionService = Depends(transaction_service),
):
    return service.create(user.id, data)


@router.put("/{transaction_id}", response_model=TransactionOut)
def update_transaction(
    transaction_id: int,
    data: TransactionIn,
    user: User = Depends(get_current_user),
    service: TransactionService = Depends(transaction_service),
):
    return service.update(user.id, transaction_id, data)


@router.delete("/{transaction_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_transaction(
    transaction_id: int,
    user: User = Depends(get_current_user),
    service: TransactionService = Depends(transaction_service),
):
    service.delete(user.id, transaction_id)
