import 'package:flutter_app/state/audio_service.dart';
import 'package:material_ui/material_ui.dart';

class GameButton extends StatelessWidget {
  const GameButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(enableFeedback: false),
      onPressed: context.withTapSound(onPressed),
      child: Text(label),
    );
  }
}
