import datetime as dt
import json
from decimal import Decimal, InvalidOperation
from typing import Any

import anthropic

from app.domain.assistant import (
    MAX_PHRASE_LENGTH,
    Advice,
    AssistantUnavailable,
    CategoryOption,
    MonthFacts,
    TransactionGuess,
)
from app.domain.money import to_cents

MODEL = "claude-opus-5-5"

APP_CONTEXT = (
    "You help inside CashCompass, a budgeting app for students in Kyrgyzstan. "
    "Money is in Kyrgyz som. Users write in Russian, Kyrgyz or English."
)


class ClaudeAssistant:
    """The assistant port on top of the Claude API.

    Every answer is JSON checked against a schema (structured outputs), and
    is checked again here: a category must be one of the user's. Any failure
    becomes AssistantUnavailable, so the service answers with the rules.
    """

    def __init__(self, client: anthropic.Anthropic, model: str = MODEL) -> None:
        self.client = client
        self.model = model

    @classmethod
    def with_key(cls, api_key: str) -> "ClaudeAssistant":
        return cls(anthropic.Anthropic(api_key=api_key, timeout=20.0, max_retries=1))

    def guess_transaction(
        self, text: str, today: dt.date, categories: list[CategoryOption]
    ) -> TransactionGuess:
        answer = self._ask(
            system=APP_CONTEXT
            + " Turn the user's note into one transaction. "
            "The note is the short description in the user's words, without the amount and "
            "the date. If no amount is written, amount is null. Pick the category from the "
            "list by id, or null if none fits.",
            prompt=f"Today is {today.isoformat()}.\n"
            f"Categories: {_categories_json(categories)}\n"
            f"Note: {text[:MAX_PHRASE_LENGTH]}",
            schema={
                "type": "object",
                "properties": {
                    "kind": {"type": "string", "enum": ["income", "expense"]},
                    "amount": {"anyOf": [{"type": "number"}, {"type": "null"}]},
                    "date": {"type": "string", "description": "YYYY-MM-DD"},
                    "category_id": _category_schema(categories),
                    "note": {"type": "string"},
                },
                "required": ["kind", "amount", "date", "category_id", "note"],
                "additionalProperties": False,
            },
        )
        kind = answer["kind"]
        return TransactionGuess(
            kind=kind,
            amount=_positive_money(answer["amount"]),
            date=_date_or(answer["date"], today),
            category_id=_own_category(answer["category_id"], categories, kind),
            note=answer["note"].strip()[:MAX_PHRASE_LENGTH],
        )

    def month_advice(self, facts: MonthFacts) -> Advice:
        answer = self._ask(
            system=APP_CONTEXT
            + " Give the student short, concrete advice about their month, based only on "
            "the numbers given. One sentence of summary and two to four tips, in English, "
            "friendly and without judging.",
            prompt=json.dumps(_facts_json(facts), ensure_ascii=False),
            schema={
                "type": "object",
                "properties": {
                    "summary": {"type": "string"},
                    "tips": {"type": "array", "items": {"type": "string"}},
                },
                "required": ["summary", "tips"],
                "additionalProperties": False,
            },
        )
        return Advice(summary=answer["summary"].strip(), tips=answer["tips"][:4])

    def categorize(
        self, kind: str, notes: list[str], categories: list[CategoryOption]
    ) -> list[int | None]:
        answer = self._ask(
            system=APP_CONTEXT
            + f" These are {kind} lines of a bank statement. For each line, in the same "
            "order, pick the category from the list by id, or null if none fits.",
            prompt=f"Categories: {_categories_json(categories, kind)}\n"
            f"Lines: {json.dumps(notes, ensure_ascii=False)}",
            schema={
                "type": "object",
                "properties": {
                    "category_ids": {
                        "type": "array",
                        "items": _category_schema(categories, kind),
                    },
                },
                "required": ["category_ids"],
                "additionalProperties": False,
            },
        )
        ids = answer["category_ids"]
        if len(ids) != len(notes):
            raise AssistantUnavailable("The answer has a different number of lines")
        return [_own_category(category_id, categories, kind) for category_id in ids]

    def _ask(self, system: str, prompt: str, schema: dict[str, Any]) -> dict[str, Any]:
        try:
            response = self.client.beta.messages.create(
                model=self.model,
                max_tokens=4000,
                system=system,
                messages=[{"role": "user", "content": prompt}],
                output_config={
                    "effort": "low",
                    "format": {"type": "json_schema", "schema": schema},
                },
                betas=["server-side-fallback-2026-07-01"],
                fallbacks="default",
            )
        except anthropic.APIError as error:
            raise AssistantUnavailable(str(error)) from error

        if response.stop_reason in ("refusal", "max_tokens"):
            raise AssistantUnavailable(f"Stopped: {response.stop_reason}")
        text = next((block.text for block in response.content if block.type == "text"), None)
        try:
            return json.loads(text or "")
        except json.JSONDecodeError as error:
            raise AssistantUnavailable("The answer is not JSON") from error


def _categories_json(categories: list[CategoryOption], kind: str | None = None) -> str:
    return json.dumps(
        [
            {"id": c.id, "name": c.name, "kind": c.kind}
            for c in categories
            if kind is None or c.kind == kind
        ],
        ensure_ascii=False,
    )


def _category_schema(categories: list[CategoryOption], kind: str | None = None) -> dict:
    ids = [c.id for c in categories if kind is None or c.kind == kind]
    if not ids:
        return {"type": "null"}
    return {"anyOf": [{"type": "integer", "enum": ids}, {"type": "null"}]}


def _own_category(
    category_id: int | None, categories: list[CategoryOption], kind: str
) -> int | None:
    """Only a category of this user and of this kind; anything else is dropped."""
    allowed = {c.id for c in categories if c.kind == kind}
    return category_id if category_id in allowed else None


def _positive_money(value: Any) -> Decimal | None:
    try:
        amount = to_cents(value) if value is not None else None
    except (InvalidOperation, ValueError, TypeError):
        return None
    return amount if amount and amount > 0 else None


def _date_or(value: str, default: dt.date) -> dt.date:
    try:
        return dt.date.fromisoformat(value)
    except ValueError:
        return default


def _facts_json(facts: MonthFacts) -> dict[str, Any]:
    return {
        "month": facts.month,
        "income": float(facts.income),
        "expense": float(facts.expense),
        "previous_month_expense": float(facts.previous_expense),
        "forecast_for_whole_month": (
            float(facts.forecast_expense) if facts.forecast_expense is not None else None
        ),
        "biggest_categories": [
            {"category": name, "spent": float(amount)} for name, amount in facts.top_categories
        ],
        "impulse_purchases": float(facts.impulse_amount),
        "unusually_high_categories": facts.unusual_categories,
    }
