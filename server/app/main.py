from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.core.migrations import run_migrations
from app.domain.errors import (
    Conflict,
    DomainError,
    InvalidCredentials,
    NotFound,
    RuleBroken,
)
from app.routers import (
    accounts,
    analytics,
    assistant,
    auth,
    budgets,
    categories,
    goals,
    recurring,
    statement_import,
    stipend,
    transactions,
)

@asynccontextmanager
async def lifespan(app: FastAPI):
    run_migrations()
    yield


app = FastAPI(title="CashCompass API", version="0.1.0", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"https?://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_methods=["*"],
    allow_headers=["*"],
)

ERROR_STATUS = {NotFound: 404, Conflict: 409, RuleBroken: 422, InvalidCredentials: 401}


@app.exception_handler(DomainError)
def domain_error(request: Request, error: DomainError) -> JSONResponse:
    return JSONResponse({"detail": error.message}, status_code=ERROR_STATUS[type(error)])


app.include_router(auth.router)
app.include_router(accounts.router)
app.include_router(categories.router)
app.include_router(transactions.router)
app.include_router(statement_import.router)
app.include_router(budgets.router)
app.include_router(analytics.router)
app.include_router(stipend.router)
app.include_router(recurring.router)
app.include_router(goals.router)
app.include_router(assistant.router)

@app.get("/health")
def health():
    """Simple check that the server is running."""
    return {"status": "ok"}