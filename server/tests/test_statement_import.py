"""Bank statement import: the CSV rules without a server, then the API."""

from datetime import date
from decimal import Decimal

import pytest

from app.domain.errors import RuleBroken
from app.domain.statement import (
    StatementLine,
    mark_duplicates,
    parse_amount,
    parse_date,
    read_statement,
    suggest_category,
)

SIGNED_CSV = """Statement of account 1234
Date,Description,Amount
01.12.2026,Glovo order,-450.00
02.12.2026,Stipend for December,"8 000,00"
03.12.2026,Yandex Go,-180
Total,,7370
"""

TWO_COLUMNS_CSV = """Дата операции;Назначение платежа;Приход;Расход
05.12.2026 14:30;Аптека Неман;;1 250,50
06.12.2026;Зачисление стипендии;8000;
""".encode("cp1251")


@pytest.mark.parametrize(
    ("text", "amount"),
    [
        ("-450.00", Decimal("-450.00")),
        ("8 000,00", Decimal("8000.00")),
        ("1,250.50", Decimal("1250.50")),
        ("1.250,50", Decimal("1250.50")),
        ("(350)", Decimal("-350.00")),
        ("+8000 KGS", Decimal("8000.00")),
        ("10,555", Decimal("10555.00")),
        ("", None),
        ("abc", None),
    ],
)
def test_parse_amount(text, amount):
    assert parse_amount(text) == amount


@pytest.mark.parametrize(
    "text", ["05.12.2026", "2026-12-05", "05/12/2026", "05.12.26", "05.12.2026 14:30"]
)
def test_parse_date(text):
    assert parse_date(text) == date(2026, 12, 5)


def test_signed_amount_column():
    statement = read_statement(SIGNED_CSV.encode())
    assert [(line.kind, line.amount, line.note) for line in statement.lines] == [
        ("expense", Decimal("450.00"), "Glovo order"),
        ("income", Decimal("8000.00"), "Stipend for December"),
        ("expense", Decimal("180.00"), "Yandex Go"),
    ]
    assert statement.skipped == 1


def test_two_columns_russian_headers_and_cp1251():
    lines = read_statement(TWO_COLUMNS_CSV).lines
    assert lines == [
        StatementLine(date(2026, 12, 5), Decimal("1250.50"), "expense", "Аптека Неман"),
        StatementLine(date(2026, 12, 6), Decimal("8000.00"), "income", "Зачисление стипендии"),
    ]


def test_semicolons_with_decimal_commas_and_a_title_line():
    content = (
        "Statement (example)\n"
        "Дата операции;Описание;Приход;Расход\n"
        "01.12.2026;Glovo: заказ;;450,00\n"
        "04.12.2026;Стипендия;8 000,00;\n"
        "Итого;;8 000,00;450,00\n"
    ).encode()
    statement = read_statement(content)
    assert [(line.kind, line.amount) for line in statement.lines] == [
        ("expense", Decimal("450.00")),
        ("income", Decimal("8000.00")),
    ]
    assert statement.skipped == 1


@pytest.mark.parametrize(
    ("content", "message"),
    [
        (b"%PDF-1.7 ...", "PDF is not supported yet"),
        (b"Name,Price\nTea,100\n", "Could not find the columns"),
        (b"Date,Amount\nTotal,0\n", "No transactions were found"),
        (b"x" * 1_000_001, "too large"),
    ],
)
def test_files_that_cannot_be_read(content, message):
    with pytest.raises(RuleBroken, match=message):
        read_statement(content)


def test_suggested_category_prefers_the_users_history():
    names = {"food": 1, "transport": 3}
    assert suggest_category("Glovo order", {}, names) == 1
    assert suggest_category("YANDEX GO  ride", {}, names) == 3
    assert suggest_category("Glovo order", {"glovo order": 9}, names) == 9
    assert suggest_category("Unknown shop", {}, names) is None
    assert suggest_category("Netflix", {}, names) is None


def test_each_saved_transaction_marks_one_line_only():
    coffee = StatementLine(date(2026, 12, 1), Decimal("180.00"), "expense", "Coffee")
    tea = StatementLine(date(2026, 12, 1), Decimal("90.00"), "expense", "Tea")
    saved = [(date(2026, 12, 1), Decimal("180.00"), "expense")]
    assert mark_duplicates([coffee, coffee, tea], saved) == [True, False, False]


@pytest.fixture
def card(client, auth_headers):
    return client.post(
        "/accounts", headers=auth_headers, json={"name": "MBank", "balance": 1000}
    ).json()["id"]


def category_id(client, headers, name):
    categories = client.get("/categories", headers=headers).json()
    return next(c["id"] for c in categories if c["name"] == name)


def preview(client, headers, account_id, content=SIGNED_CSV.encode()):
    return client.post(
        "/import/preview",
        headers=headers,
        data={"account_id": str(account_id)},
        files={"file": ("statement.csv", content, "text/csv")},
    )


def test_preview_saves_nothing_and_suggests_categories(client, auth_headers, card):
    response = preview(client, auth_headers, card)
    assert response.status_code == 200
    body = response.json()
    assert body["skipped"] == 1
    assert [row["category_id"] for row in body["rows"]] == [
        category_id(client, auth_headers, "Food"),
        category_id(client, auth_headers, "Stipend"),
        category_id(client, auth_headers, "Transport"),
    ]
    assert not any(row["duplicate"] for row in body["rows"])
    assert client.get("/transactions", headers=auth_headers).json() == []


def test_confirm_saves_rows_and_changes_the_balance(client, auth_headers, card):
    rows = preview(client, auth_headers, card).json()["rows"]
    response = client.post(
        "/import/confirm", headers=auth_headers, json={"account_id": card, "rows": rows}
    )
    assert response.status_code == 201
    assert response.json() == {"created": 3}
    accounts = client.get("/accounts", headers=auth_headers).json()
    assert accounts["total_balance"] == 1000 - 450 + 8000 - 180

    again = preview(client, auth_headers, card).json()["rows"]
    assert all(row["duplicate"] for row in again)


def test_a_category_chosen_once_is_suggested_next_time(client, auth_headers, card):
    gift = category_id(client, auth_headers, "Gift")
    rows = preview(client, auth_headers, card).json()["rows"]
    rows[1]["category_id"] = gift
    client.post("/import/confirm", headers=auth_headers, json={"account_id": card, "rows": rows})

    assert preview(client, auth_headers, card).json()["rows"][1]["category_id"] == gift


def test_confirm_checks_the_category_kind(client, auth_headers, card):
    row = {"date": "2026-12-01", "amount": 450, "kind": "expense", "note": "Glovo",
           "category_id": category_id(client, auth_headers, "Stipend")}
    response = client.post(
        "/import/confirm", headers=auth_headers, json={"account_id": card, "rows": [row]}
    )
    assert response.status_code == 422
    assert client.get("/transactions", headers=auth_headers).json() == []


def test_another_users_account_is_not_found(client, auth_headers, other_auth_headers, card):
    assert preview(client, other_auth_headers, card).status_code == 404
    row = {"date": "2026-12-01", "amount": 450, "kind": "expense",
           "category_id": category_id(client, other_auth_headers, "Food")}
    response = client.post(
        "/import/confirm", headers=other_auth_headers, json={"account_id": card, "rows": [row]}
    )
    assert response.status_code == 404


def test_unreadable_file_is_explained(client, auth_headers, card):
    response = preview(client, auth_headers, card, b"%PDF-1.7")
    assert response.status_code == 422
    assert "CSV" in response.json()["detail"]


def test_import_needs_token(client):
    assert client.post("/import/confirm", json={}).status_code == 401
