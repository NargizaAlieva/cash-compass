"""money as exact numbers: Numeric(12, 2) instead of float

Revision ID: 0005
Revises: 0004
Create Date: 2026-12-06 12:00:00
"""
from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op


revision: str = '0005'
down_revision: Union[str, None] = '0004'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

MONEY_COLUMNS = [
    ("accounts", "balance", False),
    ("transactions", "amount", False),
    ("budgets", "limit_amount", False),
    ("recurring_payments", "amount", False),
    ("goals", "target_amount", False),
    ("goals", "saved_amount", False),
    ("users", "stipend_amount", True),
]


def upgrade() -> None:
    for table, column, nullable in MONEY_COLUMNS:
        with op.batch_alter_table(table) as batch:
            batch.alter_column(
                column,
                existing_type=sa.Double(),
                type_=sa.Numeric(12, 2),
                existing_nullable=nullable,
                postgresql_using=f"round({column}::numeric, 2)",
            )


def downgrade() -> None:
    for table, column, nullable in MONEY_COLUMNS:
        with op.batch_alter_table(table) as batch:
            batch.alter_column(
                column,
                existing_type=sa.Numeric(12, 2),
                type_=sa.Double(),
                existing_nullable=nullable,
                postgresql_using=f"{column}::double precision",
            )
