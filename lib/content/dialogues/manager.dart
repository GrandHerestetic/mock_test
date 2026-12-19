import 'package:flutter_app/content/dialogues/spoken_choice.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/models/game_flags.dart';

const managerHiredNodeId = 'hired';
const managerShiftNodeId = 'shift';

Dialogue get managerDialogue {
  const id = DialogueIds.manager;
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
        freeInput: true,
        retryText: strings.nodeRetry(id, 'greeting'),
        outOfLivesNodeId: 'customers',
        choices: [
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: 'greeting',
            choiceId: 'job',
            nextNodeId: 'interview',
            match: const [
              'работа', 'работу', 'работы', 'работе', 'работать',
              'вакансия', 'вакансии', 'вакансию',
              'официант', 'официантом', 'официантка', 'официанткой',
              'job', 'waiter',
            ],
          ),
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: 'greeting',
            choiceId: 'bye',
            endsDialogue: true,
            match: const ['до свидания', 'пока', 'до встречи', 'bye', 'goodbye'],
          ),
        ],
      ),
      'interview': DialogueNode(
        id: 'interview',
        text: strings.nodeText(id, 'interview'),
        speaker: strings.nodeSpeaker(id, 'interview'),
        freeInput: true,
        retryText: strings.nodeRetry(id, 'interview'),
        outOfLivesNodeId: 'delivery',
        choices: [
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: 'interview',
            choiceId: 'hire',
            nextNodeId: managerHiredNodeId,
            setFlag: GameFlags.gotJob,
            match: const [
              'готов', 'готова', 'готовы', 'смогу', 'могу выйти',
              'согласен', 'согласна', 'да', 'ready',
            ],
          ),
        ],
      ),
      managerHiredNodeId: DialogueNode(
        id: managerHiredNodeId,
        text: strings.nodeText(id, 'hired'),
        speaker: strings.nodeSpeaker(id, 'hired'),
        freeInput: true,
        retryText: strings.nodeRetry(id, 'hired'),
        outOfLivesNodeId: 'kitchen',
        choices: [
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: 'hired',
            choiceId: 'thanks',
            nextNodeId: managerShiftNodeId,
            setFlag: GameFlags.shiftAssigned,
            match: const ['спасибо', 'благодарю', 'thanks', 'thank you'],
          ),
        ],
      ),
      for (final closingId in const ['customers', 'delivery', 'kitchen'])
        closingId: DialogueNode(
          id: closingId,
          text: strings.nodeText(id, closingId),
          choices: [
            spokenChoice(
              strings,
              dialogueId: id,
              nodeId: closingId,
              choiceId: 'bye',
              endsDialogue: true,
            ),
          ],
        ),
      managerShiftNodeId: DialogueNode(
        id: managerShiftNodeId,
        text: strings.nodeText(id, managerShiftNodeId),
        choices: [
          spokenChoice(
            strings,
            dialogueId: id,
            nodeId: managerShiftNodeId,
            choiceId: 'confirm',
            endsDialogue: true,
          ),
        ],
      ),
    },
  );
}
