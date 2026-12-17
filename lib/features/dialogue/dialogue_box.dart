import 'package:flutter_app/features/dialogue/choice_list.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:material_ui/material_ui.dart';

class DialogueBox extends StatelessWidget {
  const DialogueBox({
    super.key,
    required this.speaker,
    required this.node,
    required this.choices,
    required this.onChoose,
  });

  final String speaker;
  final DialogueNode node;
  final List<DialogueChoice> choices;
  final ValueChanged<DialogueChoice> onChoose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 8,
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(speaker, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(node.text, style: theme.textTheme.bodyLarge),
            ChoiceList(choices: choices, onChoose: onChoose),
          ],
        ),
      ),
    );
  }
}
