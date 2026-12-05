from fastapi import APIRouter, Depends, status

from app.models.user import User
from app.providers import auth_service, get_current_user
from app.schemas.user import LoginRequest, RegisterRequest, TokenResponse, UserOut, UserUpdate
from app.services.auth import AuthService

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register(data: RegisterRequest, service: AuthService = Depends(auth_service)):
    return TokenResponse(access_token=service.register(data))


@router.post("/login", response_model=TokenResponse)
def login(data: LoginRequest, service: AuthService = Depends(auth_service)):
    return TokenResponse(access_token=service.login(data))


@router.get("/me", response_model=UserOut)
def read_me(user: User = Depends(get_current_user)):
    return user


@router.put("/me", response_model=UserOut)
def update_me(
    data: UserUpdate,
    user: User = Depends(get_current_user),
    service: AuthService = Depends(auth_service),
):
    return service.update_me(user, data)
