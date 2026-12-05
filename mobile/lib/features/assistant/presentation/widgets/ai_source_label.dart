import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:flutter/material.dart';

class AiSourceLabel extends StatelessWidget {
  const AiSourceLabel(this.source, {super.key});

  final AssistantSource source;

  static String text(AssistantSource source) => switch (source) {
    AssistantSource.claude => 'by AI',
    AssistantSource.rules => 'by simple rules',
  };

  @override
  Widget build(BuildContext context) {
    final isAi = source == AssistantSource.claude;
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(isAi ? Icons.auto_awesome : Icons.rule, size: 16),
      label: Text(text(source)),
    );
  }
}
