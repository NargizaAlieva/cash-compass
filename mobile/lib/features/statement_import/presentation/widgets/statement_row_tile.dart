import 'package:cash_compass/core/ui/formatters.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:flutter/material.dart';

class StatementRowTile extends StatelessWidget {
  const StatementRowTile({
    super.key,
    required this.row,
    required this.selected,
    required this.categories,
    required this.enabled,
    required this.onToggled,
    required this.onCategoryChanged,
  });

  final StatementRow row;
  final bool selected;
  final List<Category> categories;
  final bool enabled;
  final VoidCallback onToggled;
  final ValueChanged<int> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final income = row.kind == TransactionKind.income;
    final colors = Theme.of(context).colorScheme;
    final ofKind = categories
        .where((category) => category.kind.name == row.kind.name)
        .toList();
    final categoryId = ofKind.any((c) => c.id == row.categoryId)
        ? row.categoryId
        : null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 8),
        child: Column(
          children: [
            Row(
              children: [
                Checkbox(
                  value: selected,
                  onChanged: enabled ? (_) => onToggled() : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.note.isEmpty ? 'No description' : row.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        row.duplicate
                            ? '${formatDay(row.date)} · possible duplicate'
                            : formatDay(row.date),
                        style: TextStyle(
                          color: row.duplicate
                              ? colors.error
                              : colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${income ? '+' : '-'}${formatMoney(row.amount)}',
                  style: TextStyle(
                    color: income ? Colors.green.shade700 : colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (selected)
              Padding(
                padding: const EdgeInsets.only(left: 48),
                child: DropdownButtonFormField<int>(
                  key: ValueKey('category-${row.categoryId}'),
                  initialValue: categoryId,
                  isDense: true,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    errorText: categoryId == null ? 'Choose a category' : null,
                  ),
                  items: [
                    for (final category in ofKind)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                  onChanged: enabled
                      ? (value) => onCategoryChanged(value!)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
