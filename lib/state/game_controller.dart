import 'package:flutter_app/content/dialogues/innkeeper.dart';
import 'package:flutter_app/content/dialogues/manager.dart';
import 'package:flutter_app/content/locations.dart';
import 'package:flutter_app/content/missions.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/core/lesson_text.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/models/hotspot.dart';
import 'package:flutter_app/models/location.dart';
import 'package:flutter_app/models/mission.dart';
import 'package:flutter_app/models/notebook_entry.dart';
import 'package:flutter_app/state/progress_store.dart';
import 'package:material_ui/material_ui.dart';

class GameController extends ChangeNotifier {
  GameController({
    String initialLocationId = AppConstants.startLocationId,
    this.isFirstAuth = true,
    ProgressStore? progressStore,
  }) : _locationId = initialLocationId,
       _store = progressStore {
    final saved = _store?.read();
    if (saved != null) {
      _flags.addAll(saved.flags);
      for (final entry in saved.words) {
        final key = normalizeLessonText(entry.word);
        if (key.isNotEmpty) _notebook[key] = entry;
      }
      final location = saved.location;
      if (location != null &&
          availableLocations.any((item) => item.id == location)) {
        _locationId = location;
      }
    }
    _announcedMissionIds.addAll(completedMissions.map((mission) => mission.id));
  }

  /// Entry dialogues (e.g. inn intro) run only on the first anonymous auth.
  final bool isFirstAuth;
  final ProgressStore? _store;

  String _locationId;
  String? _activeDialogueId;
  String? _activeNodeId;
  String? _inspectText;
  String? _inspectImage;
  int _dialogueLives = 0;
  bool _awaitingRetry = false;
  final Set<String> _flags = <String>{};
  final Map<String, NotebookEntry> _notebook = {};
  final Set<String> _announcedMissionIds = {};

  String get locationId => _locationId;
  GameLocation get location => locationById(_locationId);
  Dialogue? get activeDialogue =>
      _activeDialogueId == null ? null : dialogueById(_activeDialogueId!);
  DialogueNode? get activeNode =>
      activeDialogue == null || _activeNodeId == null
      ? null
      : activeDialogue!.nodes[_activeNodeId!];
  String? get inspectText => _inspectText;
  String? get inspectImage => _inspectImage;
  bool get isInspecting => _inspectText != null || _inspectImage != null;
  int get dialogueLives => _dialogueLives;
  bool get awaitingRetry => _awaitingRetry;
  Set<String> get flags => Set<String>.unmodifiable(_flags);
  List<NotebookEntry> get notebookEntries =>
      List.unmodifiable(_notebook.values);
  int get completedSteps => completedMissions.length;

  List<Mission> get completedMissions =>
      kMissions.where((mission) => hasFlag(mission.flag)).toList();

  /// First unfinished mission in chapter order, even if a later flag is set.
  Mission? get currentMission {
    for (final mission in kMissions) {
      if (!hasFlag(mission.flag)) return mission;
    }
    return null;
  }

  /// Completed missions and the current one. Later unfinished goals stay hidden.
  List<Mission> get visibleMissions {
    final current = currentMission;
    return [
      for (final mission in kMissions)
        if (hasFlag(mission.flag) || mission.id == current?.id) mission,
    ];
  }

  /// Newly completed missions since the last consume or restore.
  List<Mission> takeMissionNotices() {
    final notices = <Mission>[];
    for (final mission in completedMissions) {
      if (_announcedMissionIds.add(mission.id)) notices.add(mission);
    }
    return notices;
  }

  NotebookEntry? entryFor(String word) => _notebook[normalizeLessonText(word)];

  void saveEntry(NotebookEntry entry) {
    final key = normalizeLessonText(entry.word);
    if (key.isEmpty) return;
    _notebook[key] = entry;
    _persist();
    notifyListeners();
  }

  bool hasFlag(String flag) => _flags.contains(flag);

  List<GameLocation> get availableLocations {
    return kLocations
        .where(
          (location) =>
              location.requiredFlag == null || hasFlag(location.requiredFlag!),
        )
        .toList();
  }

  /// Match map search query against location name or address aliases.
  GameLocation? findLocationByAddress(String query) {
    final normalized = normalizeLessonText(query);
    if (normalized.isEmpty) {
      return null;
    }
    for (final location in kLocations) {
      final candidates = <String>[location.name, ...location.addresses];
      for (final candidate in candidates) {
        final needle = normalizeLessonText(candidate);
        if (needle.isNotEmpty &&
            (normalized == needle || containsPhrase(normalized, needle))) {
          return location;
        }
      }
    }
    return null;
  }

  /// Search the map and reveal address-only pins without opening them.
  GameLocation? searchMap(String query) {
    final match = findLocationByAddress(query);
    if (match == null) return null;
    if (match.addressOnly) {
      discoverLocation(match.id);
    }
    return availableLocations.any((location) => location.id == match.id)
        ? match
        : null;
  }

  /// Unlocks an address-only location pin after a successful search.
  void discoverLocation(String locationId) {
    if (locationId == LocationIds.cafe) {
      _flags.add(GameFlags.foundCafe);
      _persist();
      notifyListeners();
    }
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
    _clearInspect();
    _clearDialogueState();
    _locationId = id;
    _persist();
    notifyListeners();
  }

  void startDialogue(String dialogueId) {
    final dialogue = dialogueById(dialogueId);
    _clearInspect();
    _activeDialogueId = dialogue.id;
    _activeNodeId = _entryNodeIdFor(dialogue);
    _dialogueLives = AppConstants.dialogueLives;
    _awaitingRetry = false;
    notifyListeners();
  }

  void closeDialogue() {
    _clearDialogueState();
    notifyListeners();
  }

  /// Free-input reply: keyword hit advances; miss spends a life or ends talk.
  void submitDialogueInput(String raw) {
    final node = activeNode;
    if (node == null || !node.freeInput) {
      return;
    }
    final normalized = normalizeLessonText(raw);
    if (normalized.isEmpty) {
      return;
    }

    DialogueChoice? matched;
    for (final choice in visibleChoicesFor(node)) {
      if (choice.matchesInput(normalized)) {
        matched = choice;
        break;
      }
    }

    if (matched != null) {
      _awaitingRetry = false;
      choose(matched);
      return;
    }

    _dialogueLives -= 1;
    if (_dialogueLives <= 0) {
      final closingId = node.outOfLivesNodeId;
      if (closingId == null) {
        closeDialogue();
        return;
      }
      _activeNodeId = closingId;
      _awaitingRetry = false;
      notifyListeners();
      return;
    }
    _awaitingRetry = true;
    notifyListeners();
  }

  void dismissInspect() {
    _clearInspect();
    notifyListeners();
  }

  void _clearInspect() {
    _inspectText = null;
    _inspectImage = null;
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
      _persist();
      closeDialogue();
      return;
    }
    _activeNodeId = choice.nextNodeId;
    _awaitingRetry = false;
    _persist();
    notifyListeners();
  }

  void _clearDialogueState() {
    _activeDialogueId = null;
    _activeNodeId = null;
    _dialogueLives = 0;
    _awaitingRetry = false;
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
        _inspectImage = hotspot.inspectImage;
        notifyListeners();
    }
  }

  /// Innkeeper uses a return greeting after [GameFlags.spokeToInnkeeper].
  /// Manager resumes at hired if the player already got the job.
  String _entryNodeIdFor(Dialogue dialogue) {
    if (dialogue.id == DialogueIds.innkeeper &&
        hasFlag(GameFlags.spokeToInnkeeper)) {
      return innkeeperReturnNodeId;
    }
    if (dialogue.id == DialogueIds.manager && hasFlag(GameFlags.gotJob)) {
      return hasFlag(GameFlags.shiftAssigned)
          ? managerShiftNodeId
          : managerHiredNodeId;
    }
    return dialogue.startNodeId;
  }

  void _persist() {
    _store?.save(_flags, _notebook.values, _locationId);
  }
}

class GameScope extends InheritedNotifier<GameController> {
  const GameScope({
    required GameController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static GameController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'GameScope not found');
    return controller!;
  }

  static GameController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameScope>()?.notifier;
}
