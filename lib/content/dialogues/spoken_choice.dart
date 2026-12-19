import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/models/dialogue.dart';

DialogueChoice spokenChoice(
  AppStrings strings, {
  required String dialogueId,
  required String nodeId,
  required String choiceId,
  String? nextNodeId,
  String? goToLocationId,
  String? setFlag,
  String? requiredFlag,
  bool endsDialogue = false,
  List<String> match = const [],
}) {
  return DialogueChoice(
    text: strings.choice(dialogueId, nodeId, choiceId),
    nextNodeId: nextNodeId,
    goToLocationId: goToLocationId,
    setFlag: setFlag,
    requiredFlag: requiredFlag,
    endsDialogue: endsDialogue,
    match: match,
  );
}
