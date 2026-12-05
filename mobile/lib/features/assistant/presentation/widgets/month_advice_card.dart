import 'package:cash_compass/features/assistant/presentation/bloc/month_advice_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/widgets/ai_source_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MonthAdviceCard extends StatelessWidget {
  const MonthAdviceCard({super.key, required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<MonthAdviceBloc, MonthAdviceState>(
      builder: (context, state) {
        final advice = state.adviceFor(month);
        final loading = state.status == MonthAdviceStatus.loading;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (advice == null)
              const Text(
                'Get a few tips about this month. Only the totals and '
                'category names are sent, not your notes.',
              )
            else ...[
              Text(advice.summary, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 8),
              for (final tip in advice.tips)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(child: Text(tip)),
                    ],
                  ),
                ),
              AiSourceLabel(advice.source),
            ],
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  state.errorMessage!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: loading
                  ? null
                  : () => context.read<MonthAdviceBloc>().add(
                      MonthAdviceRequested(month),
                    ),
              icon: loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                loading
                    ? 'Thinking...'
                    : advice == null
                    ? 'Get advice'
                    : 'Ask again',
              ),
            ),
          ],
        );
      },
    );
  }
}
