import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/state/audio_service.dart';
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
              style: OutlinedButton.styleFrom(enableFeedback: false),
              onPressed: context.withTapSound(() => onChoose(choice)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(choice.text, textAlign: TextAlign.center),
              ),
            ),
          ),
      ],
    );
  }
}
