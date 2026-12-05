"""The assistant: the rules, the Claude adapter with a fake client (the real
API is never called in tests), and the API with its fallback to the rules."""

import datetime as dt
import json
from decimal import Decimal
from types import SimpleNamespace

import anthropic
import httpx2
import pytest
from fastapi import Depends
from sqlalchemy.orm import Session

from app import providers
from app.ai.claude import ClaudeAssistant
from app.ai.rules import RuleBasedAssistant
from app.core.database import get_db
from app.domain.assistant import (
    AssistantUnavailable,
    CategoryOption,
    DailyLimit,
    MonthFacts,
    advice_by_rules,
    guess_by_rules,
)
from app.main import app
from app.repositories.categories import CategoryRepository
from app.repositories.transactions import TransactionRepository
from app.services.analytics import AnalyticsService
from app.services.assistant import AssistantService

TODAY = dt.date(2026, 12, 5)
CATEGORIES = [
    CategoryOption(1, "Food", "expense"),
    CategoryOption(3, "Transport", "expense"),
    CategoryOption(11, "Stipend", "income"),
]


@pytest.mark.parametrize(
    ("text", "kind", "amount", "date", "category_id", "note"),
    [
        ("кофе 180 вчера", "expense", "180.00", dt.date(2026, 12, 4), 1, "кофе"),
        ("Yandex Go 1 250,50 сом", "expense", "1250.50", TODAY, 3, "Yandex Go"),
        ("стипендия 8000 01.12.2026", "income", "8000.00", dt.date(2026, 12, 1), 11, "стипендия"),
        ("подарок маме", "expense", None, TODAY, None, "подарок маме"),
    ],
)
def test_rules_guess_a_transaction(text, kind, amount, date, category_id, note):
    guess = guess_by_rules(text, TODAY, CATEGORIES)
    assert guess.kind == kind
    assert guess.amount == (Decimal(amount) if amount else None)
    assert guess.date == date
    assert guess.category_id == category_id
    assert guess.note == note


def facts(**changes):
    values = dict(
        month="2026-12", income=Decimal(8000), expense=Decimal(9280),
        previous_expense=Decimal(7000), forecast_expense=Decimal(30000),
        top_categories=[("Food", Decimal(4100))], impulse_amount=Decimal(350),
        unusual_categories=["Entertainment"],
    )
    return MonthFacts(**(values | changes))


def test_rules_advice_uses_the_numbers():
    advice = advice_by_rules(facts())
    assert "9280" in advice.summary
    assert any("Food: 44%" in tip for tip in advice.tips)
    assert any("Entertainment" in tip for tip in advice.tips)


def test_daily_limit_counts_per_user_and_day():
    limit = DailyLimit(per_day=2)
    assert [limit.take(1, TODAY) for _ in range(3)] == [True, True, False]
    assert limit.take(2, TODAY)
    assert limit.take(1, TODAY + dt.timedelta(days=1))


class FakeMessages:
    def __init__(self, answer=None, stop_reason="end_turn", error=None):
        self.answer, self.stop_reason, self.error = answer, stop_reason, error
        self.requests = []

    def create(self, **request):
        self.requests.append(request)
        if self.error:
            raise self.error
        return SimpleNamespace(
            stop_reason=self.stop_reason,
            content=[
                SimpleNamespace(type="thinking", thinking=""),
                SimpleNamespace(type="text", text=json.dumps(self.answer)),
            ],
        )


def claude_with(messages: FakeMessages) -> ClaudeAssistant:
    return ClaudeAssistant(SimpleNamespace(beta=SimpleNamespace(messages=messages)))


def test_claude_answer_is_checked_against_the_users_categories():
    messages = FakeMessages(
        {"kind": "expense", "amount": 180, "date": "2026-12-04",
         "category_id": 11, "note": "Coffee"}
    )
    guess = claude_with(messages).guess_transaction("кофе 180 вчера", TODAY, CATEGORIES)

    assert guess.amount == Decimal("180.00")
    assert guess.date == dt.date(2026, 12, 4)
    assert guess.category_id is None  # 11 is an income category
    request = messages.requests[0]
    assert request["model"] == "claude-opus-5-5"
    assert request["output_config"]["effort"] == "low"
    assert request["output_config"]["format"]["type"] == "json_schema"
    assert "temperature" not in request


def test_claude_categorize_keeps_the_order():
    messages = FakeMessages({"category_ids": [3, None]})
    ids = claude_with(messages).categorize("expense", ["Yandex Go", "???"], CATEGORIES)
    assert ids == [3, None]


@pytest.mark.parametrize(
    "messages",
    [
        FakeMessages(error=anthropic.APITimeoutError(request=httpx2.Request("POST", "https://x"))),
        FakeMessages({"summary": "", "tips": []}, stop_reason="refusal"),
        FakeMessages({"category_ids": [3]}),  # two lines asked, one answered
    ],
)
def test_claude_failures_become_unavailable(messages):
    with pytest.raises(AssistantUnavailable):
        claude_with(messages).categorize("expense", ["a", "b"], CATEGORIES)


@pytest.fixture(autouse=True)
def no_real_ai(monkeypatch):
    """A key in the environment must never make tests call the real API."""
    monkeypatch.setattr(providers, "claude", None)


@pytest.fixture
def use_ai(client):
    """Puts a fake AI with a limit of one answer a day behind the API."""
    messages = FakeMessages()
    limit = DailyLimit(per_day=1)

    def fake_service(db: Session = Depends(get_db)) -> AssistantService:
        return AssistantService(
            claude_with(messages),
            RuleBasedAssistant(),
            limit,
            CategoryRepository(db),
            AnalyticsService(TransactionRepository(db)),
        )

    app.dependency_overrides[providers.assistant_service] = fake_service
    yield messages
    app.dependency_overrides.pop(providers.assistant_service, None)


def test_without_a_key_the_rules_answer(client, auth_headers):
    response = client.post("/ai/transaction", headers=auth_headers, json={"text": "такси 250"})
    assert response.status_code == 200
    body = response.json()
    assert body["source"] == "rules"
    assert body["amount"] == 250
    assert body["kind"] == "expense"
    assert client.get("/transactions", headers=auth_headers).json() == []


def test_the_ai_answers_until_the_daily_limit(client, auth_headers, use_ai):
    use_ai.answer = {"summary": "A calm month.", "tips": ["Keep it up."]}
    first = client.get("/ai/advice?month=2026-12", headers=auth_headers).json()
    second = client.get("/ai/advice?month=2026-12", headers=auth_headers).json()

    assert (first["source"], first["summary"]) == ("claude", "A calm month.")
    assert second["source"] == "rules"
    assert len(use_ai.requests) == 1


def test_an_ai_error_falls_back_to_the_rules(client, auth_headers, use_ai):
    use_ai.error = anthropic.APIConnectionError(request=httpx2.Request("POST", "https://x"))
    response = client.post(
        "/ai/categories", headers=auth_headers,
        json={"kind": "expense", "notes": ["Glovo order", "Unknown"]},
    )
    body = response.json()
    assert body["source"] == "rules"
    assert len(body["category_ids"]) == 2
    assert body["category_ids"][1] is None


def test_input_is_checked(client, auth_headers):
    assert client.post("/ai/transaction", headers=auth_headers, json={"text": ""}).status_code == 422
    assert client.get("/ai/advice?month=12-2026", headers=auth_headers).status_code == 422
    assert client.post("/ai/transaction", json={"text": "кофе 180"}).status_code == 401
