from app.domain.errors import NotFound, RuleBroken
from app.domain.statement import (
    mark_duplicates,
    normalize_note,
    read_statement,
    suggest_category,
)
from app.models.transaction import Transaction
from app.schemas.statement import (
    ImportIn,
    ImportResult,
    StatementPreview,
    StatementRowOut,
)
from app.services.balances import apply_to_balances
from app.services.common import found
from app.services.ports import Accounts, Categories, Transactions


class StatementImportService:
    """Import of a bank statement in two steps: preview, then confirm.

    The preview saves nothing; the app shows the rows, the user fixes the
    categories and unticks duplicates, and only the rows sent to confirm
    become transactions. So the server keeps no half-imported file.
    """

    def __init__(
        self, transactions: Transactions, accounts: Accounts, categories: Categories
    ) -> None:
        self.transactions = transactions
        self.accounts = accounts
        self.categories = categories

    def preview(self, user_id: int, account_id: int, content: bytes) -> StatementPreview:
        found(self.accounts.get_own(user_id, account_id), "Account not found")
        statement = read_statement(content)
        lines = statement.lines

        history: dict[str, dict[str, int]] = {"income": {}, "expense": {}}
        for kind, note, category_id in self.transactions.categorized_notes(user_id):
            history[kind][normalize_note(note)] = category_id
        names: dict[str, dict[str, int]] = {"income": {}, "expense": {}}
        for category in self.categories.list_own(user_id):
            names[category.kind][category.name.lower()] = category.id

        existing = self.transactions.keys_on_account(
            user_id, account_id, min(line.date for line in lines), max(line.date for line in lines)
        )
        duplicates = mark_duplicates(lines, existing)

        return StatementPreview(
            account_id=account_id,
            skipped=statement.skipped,
            rows=[
                StatementRowOut(
                    date=line.date,
                    amount=line.amount,
                    kind=line.kind,
                    note=line.note,
                    category_id=suggest_category(line.note, history[line.kind], names[line.kind]),
                    duplicate=duplicate,
                )
                for line, duplicate in zip(lines, duplicates)
            ],
        )

    def confirm(self, user_id: int, data: ImportIn) -> ImportResult:
        """Saves all rows in one commit: either the whole import or nothing."""
        found(self.accounts.get_own(user_id, data.account_id), "Account not found")
        kinds = {category.id: category.kind for category in self.categories.list_own(user_id)}
        for row in data.rows:
            if row.category_id not in kinds:
                raise NotFound("Category not found")
            if kinds[row.category_id] != row.kind:
                raise RuleBroken(f"The category of '{row.note or row.date}' is not for {row.kind}")

        for row in data.rows:
            transaction = self.transactions.add(
                Transaction(user_id=user_id, account_id=data.account_id, **row.model_dump())
            )
            apply_to_balances(self.accounts, transaction)
        self.transactions.commit()
        return ImportResult(created=len(data.rows))
