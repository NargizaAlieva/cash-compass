import 'package:cash_compass/features/assistant/domain/usecases/suggest_transaction.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/quick_add_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class QuickAddScreen extends StatefulWidget {
  const QuickAddScreen({super.key});

  @override
  State<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends State<QuickAddScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() =>
      context.read<QuickAddBloc>().add(QuickAddSubmitted(_controller.text));

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuickAddBloc, QuickAddState>(
      listenWhen: (previous, current) => current.status == QuickAddStatus.ready,
      listener: (context, state) => context.pop(state.suggestion),
      builder: (context, state) {
        final thinking = state.status == QuickAddStatus.thinking;
        return Scaffold(
          appBar: AppBar(title: const Text('Quick add')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Write it the way you would say it. You will check '
                'everything in the form before it is saved.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                enabled: !thinking,
                maxLength: maxPhraseLength,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'What did you spend or get?',
                  hintText: 'coffee 180 yesterday',
                  errorText: state.errorMessage,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: thinking ? null : _submit,
                icon: thinking
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(thinking ? 'Thinking...' : 'Fill the form'),
              ),
            ],
          ),
        );
      },
    );
  }
}
