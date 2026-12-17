import 'package:flutter_app/content/locations.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/models/hotspot.dart';
import 'package:flutter_app/models/location.dart';
import 'package:material_ui/material_ui.dart';

class GameController extends ChangeNotifier {
  GameController({
    String initialLocationId = AppConstants.startLocationId,
    this.isFirstAuth = true,
  }) : _locationId = initialLocationId;

  /// Entry dialogues (e.g. inn intro) run only on the first anonymous auth.
  final bool isFirstAuth;

  String _locationId;
  String? _activeDialogueId;
  String? _activeNodeId;
  String? _inspectText;
  final Set<String> _flags = <String>{};
  final Set<String> _playedEntryDialogues = <String>{};

  String get locationId => _locationId;
  GameLocation get location => locationById(_locationId);
  Dialogue? get activeDialogue =>
      _activeDialogueId == null ? null : dialogueById(_activeDialogueId!);
  DialogueNode? get activeNode =>
      activeDialogue == null || _activeNodeId == null
          ? null
          : activeDialogue!.nodes[_activeNodeId!];
  String? get inspectText => _inspectText;
  Set<String> get flags => Set<String>.unmodifiable(_flags);

  bool hasFlag(String flag) => _flags.contains(flag);

  List<GameLocation> get availableLocations {
    return kLocations
        .where(
          (location) =>
              location.requiredFlag == null || hasFlag(location.requiredFlag!),
        )
        .toList();
  }

  List<Hotspot> get visibleHotspots {
    return location.hotspots
        .where(
          (hotspot) =>
              hotspot.requiredFlag == null || hasFlag(hotspot.requiredFlag!),
        )
        .toList();
  }

  List<DialogueChoice> visibleChoicesFor(DialogueNode node) {
    return node.choices
        .where(
          (choice) =>
              choice.requiredFlag == null || hasFlag(choice.requiredFlag!),
        )
        .toList();
  }

  void goToLocation(String id) {
    _inspectText = null;
    _activeDialogueId = null;
    _activeNodeId = null;
    _locationId = id;
    _maybeStartEntryDialogue();
    notifyListeners();
  }

  void startDialogue(String dialogueId) {
    final dialogue = dialogueById(dialogueId);
    _inspectText = null;
    _activeDialogueId = dialogue.id;
    _activeNodeId = dialogue.startNodeId;
    notifyListeners();
  }

  void closeDialogue() {
    _activeDialogueId = null;
    _activeNodeId = null;
    notifyListeners();
  }

  void dismissInspect() {
    _inspectText = null;
    notifyListeners();
  }

  void choose(DialogueChoice choice) {
    if (choice.setFlag != null) {
      _flags.add(choice.setFlag!);
    }
    if (choice.goToLocationId != null) {
      goToLocation(choice.goToLocationId!);
      return;
    }
    if (choice.endsDialogue || choice.nextNodeId == null) {
      closeDialogue();
      return;
    }
    _activeNodeId = choice.nextNodeId;
    notifyListeners();
  }

  void activateHotspot(Hotspot hotspot) {
    if (hotspot.requiredFlag != null && !hasFlag(hotspot.requiredFlag!)) {
      return;
    }
    switch (hotspot.action) {
      case HotspotAction.goToLocation:
        if (hotspot.targetLocationId != null) {
          goToLocation(hotspot.targetLocationId!);
        }
      case HotspotAction.startDialogue:
        if (hotspot.dialogueId != null) {
          startDialogue(hotspot.dialogueId!);
        }
      case HotspotAction.inspect:
        _inspectText = hotspot.inspectText;
        notifyListeners();
    }
  }

  void _maybeStartEntryDialogue() {
    if (!isFirstAuth) {
      return;
    }
    final entryId = location.entryDialogueId;
    if (entryId == null || _playedEntryDialogues.contains(entryId)) {
      return;
    }
    _playedEntryDialogues.add(entryId);
    final dialogue = dialogueById(entryId);
    _activeDialogueId = dialogue.id;
    _activeNodeId = dialogue.startNodeId;
  }
}

class GameScope extends InheritedNotifier<GameController> {
  const GameScope({
    required GameController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static GameController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GameScope>();
    assert(scope != null, 'GameScope not found');
    return scope!.notifier!;
  }
}
