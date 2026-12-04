import 'package:cash_compass/core/ui/formatters.dart';
import 'package:cash_compass/features/analytics/domain/entities/month_analytics.dart';
import 'package:cash_compass/features/analytics/presentation/widgets/analytics_section.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/goals/presentation/bloc/goals_bloc.dart';
import 'package:cash_compass/features/goals/domain/usecases/calculate_what_if.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "What if I spend 30% less on Food?" -> money per month and per year,
/// and how much sooner the first goal is reached.
///
/// Everything is calculated on the phone from data that is already loaded,
/// so moving the slider is instant. The chosen category and percent are
/// pure screen state, so setState is enough here.
class WhatIfBlock extends StatefulWidget {
  const WhatIfBlock({super.key, required this.byCategory, required this.categories});

  final List<CategoryAmount> byCategory;
  final List<Category> categories;

  @override
  State<WhatIfBlock> createState() => _WhatIfBlockState();
}

class _WhatIfBlockState extends State<WhatIfBlock> {
  int? _categoryId;
  double _percent = 30;

  @override
  Widget build(BuildContext context) {
    final items = widget.byCategory.where((c) => c.categoryId != null).toList();
    if (items.isEmpty) {
      return const Text('Add some expenses to try it');
    }
    final selected =
        items.where((c) => c.categoryId == _categoryId).firstOrNull ?? items.first;
    final goals = context.select((GoalsBloc bloc) => bloc.state.goals);
    final saving = context.select((GoalsBloc bloc) => bloc.state.monthlySaving);
    
    final result = const CalculateWhatIf()(
      WhatIfParams(
        monthlySpending: selected.amount,
        percent: _percent,
        goals: goals,
        monthlySaving: saving,
      ),
    );
    final theme = Theme.of(context);

    final goal = result.goal;
    final sooner = result.monthsSooner;
    String? goalText;
    if (goal != null && result.reachableOnlyThisWay) {
      goalText = '"${goal.name}" would be reached in ${result.monthsAfter} months';
    } else if (goal != null && sooner != null) {
      goalText = '"${goal.name}" $sooner months sooner '
          '(${result.monthsAfter} instead of ${result.monthsNow})';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButton<int>(
          value: selected.categoryId,
          isExpanded: true,
          items: [
            for (final item in items)
              DropdownMenuItem(
                value: item.categoryId,
                child: Text(
                  '${categoryLook(widget.categories, item.categoryId).name} · '
                  '${formatMoney(item.amount)}',
                ),
              ),
          ],
          onChanged: (value) => setState(() => _categoryId = value),
        ),
        Row(
          children: [
            const Text('Spend less by'),
            Expanded(
              child: Slider(
                value: _percent,
                max: 100,
                divisions: 20,
                label: '${_percent.round()}%',
                onChanged: (value) => setState(() => _percent = value),
              ),
            ),
            Text('${_percent.round()}%'),
          ],
        ),
        Text(
          '+${formatMoney(result.monthlyCut.roundToDouble())} a month · '
          '+${formatMoney(result.yearlyCut.roundToDouble())} a year',
          style: theme.textTheme.titleMedium,
        ),
        if (goalText != null) ...[
          const SizedBox(height: 4),
          Text(goalText),
        ],
      ],
    );
  }
}
