from fastapi import APIRouter, Depends, File, Form, UploadFile, status

from app.domain.statement import MAX_STATEMENT_BYTES
from app.models.user import User
from app.providers import get_current_user, statement_import_service
from app.schemas.statement import ImportIn, ImportResult, StatementPreview
from app.services.statement_import import StatementImportService

router = APIRouter(prefix="/import", tags=["import"])


@router.post("/preview", response_model=StatementPreview)
def preview_statement(
    account_id: int = Form(),
    file: UploadFile = File(description="Bank statement as CSV, at most 1 MB"),
    user: User = Depends(get_current_user),
    service: StatementImportService = Depends(statement_import_service),
):
    """Reads the file and shows what would be imported. Nothing is saved."""
    return service.preview(user.id, account_id, file.file.read(MAX_STATEMENT_BYTES + 1))


@router.post("/confirm", response_model=ImportResult, status_code=status.HTTP_201_CREATED)
def confirm_import(
    data: ImportIn,
    user: User = Depends(get_current_user),
    service: StatementImportService = Depends(statement_import_service),
):
    """Saves the checked rows as transactions, all in one go."""
    return service.confirm(user.id, data)
