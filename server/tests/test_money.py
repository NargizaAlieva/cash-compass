"""Money is exact: Decimal with two digits after the point, never float."""

from decimal import Decimal

import pytest
from pydantic import BaseModel, ValidationError

from app.domain.money import to_cents
from app.schemas.money import MoneyIn


class Amount(BaseModel):
    value: MoneyIn


@pytest.mark.parametrize(
    ("raw", "cents"),
    [(10.555, "10.56"), ("0.005", "0.01"), (0.1, "0.10"), (422, "422.00"), ("-2.345", "-2.35")],
)
def test_to_cents_rounds_half_up(raw, cents):
    assert to_cents(raw) == Decimal(cents)


def test_input_amounts_become_exact_decimals():
    assert Amount(value=0.1).value + Amount(value=0.2).value == Decimal("0.30")


@pytest.mark.parametrize("raw", ["abc", None, "NaN"])
def test_input_rejects_what_is_not_a_number(raw):
    with pytest.raises(ValidationError):
        Amount(value=raw)


def test_many_small_expenses_leave_an_exact_balance(client, auth_headers):
    account = client.post(
        "/accounts", headers=auth_headers, json={"name": "Cash", "balance": 1000}
    ).json()
    food = next(
        c for c in client.get("/categories", headers=auth_headers).json() if c["name"] == "Food"
    )
    for _ in range(10):
        client.post(
            "/transactions", headers=auth_headers,
            json={"kind": "expense", "amount": 0.1, "account_id": account["id"],
                  "category_id": food["id"], "date": "2026-12-05"},
        )

    body = client.get("/accounts", headers=auth_headers).json()
    assert body["accounts"][0]["balance"] == 999.0
    assert body["total_balance"] == 999.0
