"""Reads a bank statement (CSV) into lines that can become transactions.

Banks name and order their columns differently, so the columns are found by
their header (English or Russian). The amount can be one signed column
(minus is an expense) or two columns, one for income and one for expenses.
Nothing here is saved: the user checks the lines first.
"""

import csv
import datetime as dt
import io
import re
from collections import Counter
from dataclasses import dataclass
from decimal import Decimal, InvalidOperation

from app.domain.errors import RuleBroken
from app.domain.money import to_cents

MAX_STATEMENT_BYTES = 1_000_000
MAX_LINES = 1000
NOTE_LENGTH = 200

DATE_HEADERS = ("date", "дата", "transaction date", "operation date", "posting date")
AMOUNT_HEADERS = ("amount", "sum", "сумма")
INCOME_HEADERS = ("income", "credit", "приход", "поступление", "зачисление", "кредит")
EXPENSE_HEADERS = ("expense", "debit", "расход", "списание", "дебет")
NOTE_HEADERS = (
    "description", "details", "note", "merchant", "payee",
    "описание", "назначение", "детали", "комментарий", "получатель",
)

DELIMITERS = (";", ",", "\t")
DATE_FORMATS = ("%d.%m.%Y", "%Y-%m-%d", "%d/%m/%Y", "%d.%m.%y")

KEYWORDS = {
    "food": ("cafe", "кафе", "restaurant", "ресторан", "glovo", "namba food", "kfc",
             "burger", "pizza", "пицца", "coffee", "кофе", "столовая"),
    "groceries": ("globus", "глобус", "frunze", "фрунзе", "народный", "narodnyi",
                  "supermarket", "супермаркет", "magnum"),
    "transport": ("taxi", "такси", "yandex go", "uber", "bus", "автобус", "азс", "fuel"),
    "housing": ("rent", "аренда", "коммунал", "электроэнерг", "water supply"),
    "entertainment": ("cinema", "кинотеатр", "steam", "playstation"),
    "health": ("pharmacy", "аптека", "clinic", "клиника", "hospital"),
    "education": ("university", "университет", "course", "курсы", "books", "книги"),
    "clothes": ("clothes", "одежда", "zara", "lc waikiki", "shoes", "обувь"),
    "subscriptions": ("netflix", "spotify", "youtube", "apple.com", "megacom", "beeline"),
    "stipend": ("stipend", "стипенд"),
    "salary": ("salary", "зарплат", "заработная плата"),
}


@dataclass(frozen=True)
class StatementLine:
    date: dt.date
    amount: Decimal
    kind: str
    note: str


@dataclass(frozen=True)
class Statement:
    lines: list[StatementLine]
    skipped: int


def read_statement(content: bytes) -> Statement:
    """The lines of a CSV statement. Rows without a date or an amount
    (titles, totals) are skipped and counted."""
    if len(content) > MAX_STATEMENT_BYTES:
        raise RuleBroken("The file is too large: at most 1 MB")
    if content.startswith(b"%PDF"):
        raise RuleBroken("PDF is not supported yet: export the statement as CSV")
    rows, header_index, columns = _find_table(_decode(content))
    lines, skipped = [], 0
    for row in rows[header_index + 1:]:
        line = _read_line(row, columns)
        if line is None:
            skipped += 1 if any(cell.strip() for cell in row) else 0
        else:
            lines.append(line)

    if not lines:
        raise RuleBroken("No transactions were found in the file")
    if len(lines) > MAX_LINES:
        raise RuleBroken(f"Too many lines: at most {MAX_LINES} at once")
    return Statement(lines=lines, skipped=skipped)


def parse_amount(text: str) -> Decimal | None:
    """'1 250,50', '1,250.50', '-350', '(350)', '+8000 KGS' -> Decimal."""
    text = text.strip().replace("−", "-")
    negative = text.startswith("-") or (text.startswith("(") and text.endswith(")"))
    digits = re.sub(r"[^0-9.,]", "", text)
    if not digits:
        return None
    if "," in digits and "." in digits:
        thousands = "," if digits.rfind(".") > digits.rfind(",") else "."
        digits = digits.replace(thousands, "").replace(",", ".")
    elif "," in digits:
        decimal_comma = re.search(r",\d{1,2}$", digits)
        digits = digits.replace(",", "." if decimal_comma else "")
    if digits.count(".") > 1:
        return None
    try:
        amount = to_cents(digits)
    except InvalidOperation:
        return None
    return -amount if negative else amount


def parse_date(text: str) -> dt.date | None:
    """'05.12.2026', '2026-12-05', '05/12/2026', '05.12.26', also with a time."""
    words = text.strip().split()
    if not words:
        return None
    for date_format in DATE_FORMATS:
        try:
            return dt.datetime.strptime(words[0], date_format).date()
        except ValueError:
            continue
    return None


def normalize_note(note: str) -> str:
    return " ".join(note.lower().split())


def suggest_category(
    note: str, history: dict[str, int], categories_by_name: dict[str, int]
) -> int | None:
    """A category for a line of one kind: the one the user chose for the same
    description before, else a default category whose keyword is in it."""
    key = normalize_note(note)
    if key in history:
        return history[key]
    for name, words in KEYWORDS.items():
        if name in categories_by_name and any(word in key for word in words):
            return categories_by_name[name]
    return None


def mark_duplicates(
    lines: list[StatementLine], existing: list[tuple[dt.date, Decimal, str]]
) -> list[bool]:
    """True for a line that is probably saved already: the account has a
    transaction of the same day, amount and kind. Each saved transaction
    matches one line only, so two equal coffees on one day are told apart."""
    left = Counter(existing)
    result = []
    for line in lines:
        key = (line.date, line.amount, line.kind)
        result.append(left[key] > 0)
        left[key] -= 1
    return result


def _decode(content: bytes) -> str:
    try:
        return content.decode("utf-8-sig")
    except UnicodeDecodeError:
        return content.decode("cp1251")


def _find_table(text: str) -> tuple[list[list[str]], int, dict[str, int]]:
    """Tries each separator until a header row is found. ';' goes first:
    with it, amounts such as 450,00 are not cut in two."""
    for delimiter in DELIMITERS:
        rows = list(csv.reader(io.StringIO(text), delimiter=delimiter))
        found = _find_header(rows)
        if found is not None:
            return rows, *found
    raise RuleBroken("Could not find the columns: the file needs a date and an amount")


def _find_header(rows: list[list[str]]) -> tuple[int, dict[str, int]] | None:
    """The first row that names a date column and an amount column."""
    for index, row in enumerate(rows[:30]):
        names = [normalize_note(cell) for cell in row]
        columns = {
            key: position
            for key, headers in (
                ("date", DATE_HEADERS),
                ("amount", AMOUNT_HEADERS),
                ("income", INCOME_HEADERS),
                ("expense", EXPENSE_HEADERS),
                ("note", NOTE_HEADERS),
            )
            if (position := _column(names, headers)) is not None
        }
        if "date" in columns and columns.keys() & {"amount", "income", "expense"}:
            return index, columns
    return None


def _column(names: list[str], headers: tuple[str, ...]) -> int | None:
    for position, name in enumerate(names):
        if any(name == header or name.startswith(header + " ") for header in headers):
            return position
    return None


def _read_line(row: list[str], columns: dict[str, int]) -> StatementLine | None:
    def cell(key: str) -> str:
        position = columns.get(key)
        return row[position] if position is not None and position < len(row) else ""

    date = parse_date(cell("date"))
    if date is None:
        return None
    income, expense = parse_amount(cell("income")), parse_amount(cell("expense"))
    signed = parse_amount(cell("amount"))
    if income:
        signed = abs(income)
    elif expense:
        signed = -abs(expense)
    if not signed:
        return None
    return StatementLine(
        date=date,
        amount=abs(signed),
        kind="income" if signed > 0 else "expense",
        note=" ".join(cell("note").split())[:NOTE_LENGTH],
    )
