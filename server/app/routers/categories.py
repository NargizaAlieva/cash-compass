from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.deps import get_current_user
from app.models.category import Category
from app.models.user import User
from app.repositories.budgets import BudgetRepository
from app.repositories.categories import CategoryRepository
from app.repositories.recurring import RecurringRepository
from app.repositories.transactions import TransactionRepository
from app.schemas.category import CategoryCreate, CategoryKind, CategoryOut, CategoryUpdate

router = APIRouter(prefix="/categories", tags=["categories"])


def get_own_category(category_id: int, user: User, db: Session) -> Category:
    """Find the category and make sure it belongs to this user."""
    category = CategoryRepository(db).get_own(user.id, category_id)
    if category is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Category not found")
    return category


def ensure_name_is_free(
    db: Session, user_id: int, kind: str, name: str, exclude_id: int | None = None
) -> None:
    """Two categories of the same kind cannot have the same name."""
    if CategoryRepository(db).name_taken(user_id, kind, name, exclude_id):
        raise HTTPException(status.HTTP_409_CONFLICT, "Category with this name already exists")


@router.get("", response_model=list[CategoryOut])
def list_categories(
    kind: CategoryKind | None = None,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    return CategoryRepository(db).list_own(current_user.id, kind)


@router.post("", response_model=CategoryOut, status_code=status.HTTP_201_CREATED)
def create_category(
    data: CategoryCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    categories = CategoryRepository(db)
    ensure_name_is_free(db, current_user.id, data.kind, data.name)
    category = categories.add(Category(user_id=current_user.id, **data.model_dump()))
    categories.commit()
    return categories.refresh(category)


@router.put("/{category_id}", response_model=CategoryOut)
def update_category(
    category_id: int,
    data: CategoryUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    categories = CategoryRepository(db)
    category = get_own_category(category_id, current_user, db)
    if data.name is not None:
        ensure_name_is_free(db, current_user.id, category.kind, data.name, exclude_id=category.id)
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(category, field, value)
    categories.commit()
    return categories.refresh(category)


@router.delete("/{category_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_category(
    category_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    categories = CategoryRepository(db)
    category = get_own_category(category_id, current_user, db)
    if TransactionRepository(db).uses_category(category.id):
        raise HTTPException(
            status.HTTP_409_CONFLICT, "Category is used by transactions. Delete them first."
        )
    if RecurringRepository(db).uses_category(category.id):
        raise HTTPException(
            status.HTTP_409_CONFLICT, "Category is used by a regular payment. Delete it first."
        )

    BudgetRepository(db).delete_for_category(category.id)
    categories.delete(category)
    categories.commit()
