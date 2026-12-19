import 'package:flutter_app/features/dialogue/dialogue_box.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

class DialogueOverlay extends StatelessWidget {
  const DialogueOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final dialogue = game.activeDialogue;
    final node = game.activeNode;
    if (dialogue == null || node == null) {
      return const SizedBox.shrink();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DialogueBox(
                speaker: node.speaker ?? dialogue.speaker,
                node: node,
                choices: game.visibleChoicesFor(node),
                onChoose: game.choose,
                lives: game.dialogueLives,
                awaitingRetry: game.awaitingRetry,
                onSubmitInput: game.submitDialogueInput,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
