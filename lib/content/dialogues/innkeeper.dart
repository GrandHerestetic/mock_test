import 'package:flutter_app/content/dialogues/spoken_choice.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/models/game_flags.dart';

/// Start node after the player has already spoken to the innkeeper once.
const String innkeeperReturnNodeId = 'greeting_again';

Dialogue get innkeeperDialogue {
  const id = DialogueIds.innkeeper;
  final strings = AppStrings.instance;
  DialogueChoice choice(
    String nodeId,
    String choiceId, {
    String? nextNodeId,
    String? setFlag,
    bool endsDialogue = false,
  }) {
    return spokenChoice(
      strings,
      dialogueId: id,
      nodeId: nodeId,
      choiceId: choiceId,
      nextNodeId: nextNodeId,
      setFlag: setFlag,
      endsDialogue: endsDialogue,
    );
  }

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
          choice('greeting', 'about', nextNodeId: 'about'),
          choice(
            'greeting',
            'none',
            setFlag: GameFlags.spokeToInnkeeper,
            endsDialogue: true,
          ),
        ],
      ),
      'greeting_again': DialogueNode(
        id: 'greeting_again',
        text: strings.nodeText(id, 'greeting_again'),
        speaker: strings.nodeSpeaker(id, 'greeting_again'),
        choices: [
          choice('greeting_again', 'square', nextNodeId: 'square'),
          choice('greeting_again', 'details', nextNodeId: 'details'),
          choice('greeting_again', 'room', nextNodeId: 'room'),
          choice('greeting_again', 'bye', endsDialogue: true),
        ],
      ),
      'square': DialogueNode(
        id: 'square',
        text: strings.nodeText(id, 'square'),
        speaker: strings.nodeSpeaker(id, 'square'),
        choices: [
          choice(
            'square',
            'farewell',
            nextNodeId: 'farewell',
            setFlag: GameFlags.heardAboutSquare,
          ),
        ],
      ),
      'about': DialogueNode(
        id: 'about',
        text: strings.nodeText(id, 'about'),
        speaker: strings.nodeSpeaker(id, 'about'),
        choices: [
          choice('about', 'details', nextNodeId: 'details'),
          choice('about', 'farewell', nextNodeId: 'farewell'),
        ],
      ),
      'details': DialogueNode(
        id: 'details',
        text: strings.nodeText(id, 'details'),
        speaker: strings.nodeSpeaker(id, 'details'),
        choices: [choice('details', 'farewell', nextNodeId: 'farewell')],
      ),
      'room': DialogueNode(
        id: 'room',
        text: strings.nodeText(id, 'room'),
        speaker: strings.nodeSpeaker(id, 'room'),
        choices: [choice('room', 'farewell', nextNodeId: 'farewell')],
      ),
      'farewell': DialogueNode(
        id: 'farewell',
        text: strings.nodeText(id, 'farewell'),
        speaker: strings.nodeSpeaker(id, 'farewell'),
        choices: [
          choice(
            'farewell',
            'thanks',
            setFlag: GameFlags.spokeToInnkeeper,
            endsDialogue: true,
          ),
        ],
      ),
    },
  );
}
