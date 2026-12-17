import 'package:flutter_app/models/dialogue.dart';
import 'package:material_ui/material_ui.dart';

class ChoiceList extends StatelessWidget {
  const ChoiceList({
    super.key,
    required this.choices,
    required this.onChoose,
  });

  final List<DialogueChoice> choices;
  final ValueChanged<DialogueChoice> onChoose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final choice in choices)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton(
              onPressed: () => onChoose(choice),
              child: Text(choice.text),
            ),
          ),
      ],
    );
  }
}
