import 'package:flutter_app/content/dialogues/spoken_choice.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/dialogue.dart';

Dialogue get introDialogue {
  const id = DialogueIds.intro;
  final strings = AppStrings.instance;
  return Dialogue(
    id: id,
    speaker: strings.dialogueSpeaker(id),
    startNodeId: 'arrive',
    nodes: {
      'arrive': DialogueNode(
        id: 'arrive',
        text: strings.nodeText(id, 'arrive'),
        speaker: strings.nodeSpeaker(id, 'arrive'),
        choices: [
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: 'arrive',
            choiceId: 'look',
            nextNodeId: 'look',
          ),
        ],
      ),
      'look': DialogueNode(
        id: 'look',
        text: strings.nodeText(id, 'look'),
        speaker: strings.nodeSpeaker(id, 'look'),
        choices: [
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: 'look',
            choiceId: 'hint',
            nextNodeId: 'hint',
          ),
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: 'look',
            choiceId: 'explore',
            endsDialogue: true,
          ),
        ],
      ),
      'hint': DialogueNode(
        id: 'hint',
        text: strings.nodeText(id, 'hint'),
        speaker: strings.nodeSpeaker(id, 'hint'),
        choices: [
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: 'hint',
            choiceId: 'ok',
            endsDialogue: true,
          ),
        ],
      ),
    },
  );
}
