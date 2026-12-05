from fastapi import APIRouter, Depends, status

from app.models.user import User
from app.providers import category_service, get_current_user
from app.schemas.category import CategoryCreate, CategoryKind, CategoryOut, CategoryUpdate
from app.services.categories import CategoryService

router = APIRouter(prefix="/categories", tags=["categories"])


@router.get("", response_model=list[CategoryOut])
def list_categories(
    kind: CategoryKind | None = None,
    user: User = Depends(get_current_user),
    service: CategoryService = Depends(category_service),
):
    return service.list(user.id, kind)


@router.post("", response_model=CategoryOut, status_code=status.HTTP_201_CREATED)
def create_category(
    data: CategoryCreate,
    user: User = Depends(get_current_user),
    service: CategoryService = Depends(category_service),
):
    return service.create(user.id, data)


@router.put("/{category_id}", response_model=CategoryOut)
def update_category(
    category_id: int,
    data: CategoryUpdate,
    user: User = Depends(get_current_user),
    service: CategoryService = Depends(category_service),
):
    return service.update(user.id, category_id, data)


@router.delete("/{category_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_category(
    category_id: int,
    user: User = Depends(get_current_user),
    service: CategoryService = Depends(category_service),
):
    service.delete(user.id, category_id)
