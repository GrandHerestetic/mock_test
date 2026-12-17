import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/models/game_flags.dart';

Dialogue get innkeeperDialogue {
  const id = DialogueIds.innkeeper;
  final strings = AppStrings.instance;
  return Dialogue(
    id: id,
    speaker: strings.dialogueSpeaker(id),
    startNodeId: 'greeting',
    nodes: {
      'greeting': DialogueNode(
        id: 'greeting',
        text: strings.nodeText(id, 'greeting'),
        speaker: strings.nodeSpeaker(id, 'greeting'),
        choices: [
          DialogueChoice(
            text: strings.choice(id, 'greeting', 'about'),
            nextNodeId: 'about',
          ),
          DialogueChoice(
            text: strings.choice(id, 'greeting', 'none'),
            setFlag: GameFlags.spokeToInnkeeper,
            endsDialogue: true,
          ),
        ],
      ),
      'about': DialogueNode(
        id: 'about',
        text: strings.nodeText(id, 'about'),
        speaker: strings.nodeSpeaker(id, 'about'),
        choices: [
          DialogueChoice(
            text: strings.choice(id, 'about', 'farewell'),
            nextNodeId: 'farewell',
          ),
        ],
      ),
      'farewell': DialogueNode(
        id: 'farewell',
        text: strings.nodeText(id, 'farewell'),
        speaker: strings.nodeSpeaker(id, 'farewell'),
        choices: [
          DialogueChoice(
            text: strings.choice(id, 'farewell', 'thanks'),
            setFlag: GameFlags.spokeToInnkeeper,
            endsDialogue: true,
          ),
        ],
      ),
    },
  );
}
