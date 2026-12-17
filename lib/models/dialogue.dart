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
  });

  final String id;
  final String text;

  /// Overrides [Dialogue.speaker] for this line when set.
  final String? speaker;
  final List<DialogueChoice> choices;
}

class DialogueChoice {
  const DialogueChoice({
    required this.text,
    this.nextNodeId,
    this.goToLocationId,
    this.setFlag,
    this.requiredFlag,
    this.endsDialogue = false,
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
}
