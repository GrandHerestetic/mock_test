import 'package:flutter_app/core/lesson_text.dart';

/// A conversation graph: NPC line, player choices, flags, node or location jumps.
class Dialogue {
  const Dialogue({
    required this.id,
    required this.speaker,
    required this.startNodeId,
    required this.nodes,
  });

  final String id;
  final String speaker;
  final String startNodeId;
  final Map<String, DialogueNode> nodes;

  DialogueNode get start => node(startNodeId);

  DialogueNode node(String id) {
    final found = nodes[id];
    if (found == null) {
      throw StateError('Dialogue "${this.id}" has no node "$id"');
    }
    return found;
  }
}

class DialogueNode {
  const DialogueNode({
    required this.id,
    required this.text,
    this.speaker,
    this.choices = const [],
    this.freeInput = false,
    this.retryText,
    this.outOfLivesNodeId,
  });

  final String id;
  final String text;

  /// Overrides [Dialogue.speaker] for this line when set.
  final String? speaker;
  final List<DialogueChoice> choices;

  /// When true, the player types a reply instead of tapping choice buttons.
  final bool freeInput;

  /// Shown after a wrong free-input answer while lives remain.
  final String? retryText;

  /// Optional closing line instead of immediately ending the conversation.
  final String? outOfLivesNodeId;
}

class DialogueChoice {
  const DialogueChoice({
    required this.text,
    this.nextNodeId,
    this.goToLocationId,
    this.setFlag,
    this.requiredFlag,
    this.endsDialogue = false,
    this.match = const [],
  });

  final String text;

  /// Next node in this dialogue. Ignored if [endsDialogue] or [goToLocationId].
  final String? nextNodeId;
  final String? goToLocationId;

  /// Story/inventory flag granted when this choice is picked.
  final String? setFlag;

  /// Hide the choice until this flag is true.
  final String? requiredFlag;
  final bool endsDialogue;

  /// Keywords for free-input matching (case-insensitive [contains]).
  /// When empty, [text] is used as the only keyword.
  final List<String> match;

  /// Keywords checked against player input.
  List<String> get matchKeywords {
    if (match.isNotEmpty) {
      return match;
    }
    final trimmed = text.trim();
    return trimmed.isEmpty ? const [] : [trimmed];
  }

  bool matchesInput(String normalizedInput) {
    for (final keyword in matchKeywords) {
      final needle = normalizeLessonText(keyword);
      if (needle.isNotEmpty && containsPhrase(normalizedInput, needle)) {
        // «Я не готов» must not count as accepting a shift.
        return !containsPhrase(normalizedInput, 'не $needle');
      }
    }
    return false;
  }
}
