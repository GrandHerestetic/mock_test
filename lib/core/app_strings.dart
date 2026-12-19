import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_app/models/notebook_entry.dart';

class AppStrings {
  AppStrings(this._root);

  final Map<String, dynamic> _root;

  static AppStrings? _instance;
  static const assetPath = 'assets/data/strings.json';

  static AppStrings get instance {
    final loaded = _instance;
    if (loaded == null) {
      throw StateError('AppStrings.load() was not called');
    }
    return loaded;
  }

  static bool get isLoaded => _instance != null;

  Map<String, dynamic> get raw => _root;

  static Future<AppStrings> ensureLoaded({AssetBundle? bundle}) async {
    return _instance ?? await load(bundle: bundle);
  }

  static Future<AppStrings> load({AssetBundle? bundle}) async {
    final source = await (bundle ?? rootBundle).loadString(assetPath);
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('strings.json must be a JSON object');
    }
    return restore(decoded);
  }

  static AppStrings restore(Map<String, dynamic> json) {
    return _instance = AppStrings(json);
  }

  static void debugLoad(Map<String, dynamic> json) {
    restore(json);
  }

  static void debugReset() {
    _instance = null;
  }

  Map<String, dynamic> get _ui => _map(_root, 'ui');

  String get appTitle => _string(_ui, 'appTitle');
  String get homeTab => _string(_ui, 'homeTab');
  String get vocabularyTab => _string(_ui, 'vocabularyTab');
  String get lessonsTab => _string(_ui, 'lessonsTab');
  String get profileTab => _string(_ui, 'profileTab');
  String get courseLanguage => _string(_ui, 'courseLanguage');
  String get beginner => _string(_ui, 'beginner');
  String get continueGame => _string(_ui, 'continueGame');
  String get progressTitle => _string(_ui, 'progressTitle');
  String get interfaceSounds => _string(_ui, 'interfaceSounds');
  String get completedSteps => _string(_ui, 'completedSteps');
  String get openLocations => _string(_ui, 'openLocations');
  String get savedWords => _string(_ui, 'savedWords');
  String get mapTitle => _string(_ui, 'mapTitle');
  String get mapPrompt => _string(_ui, 'mapPrompt');
  String get here => _string(_ui, 'here');
  String get mapTooltip => _string(_ui, 'mapTooltip');
  String get retry => _string(_ui, 'retry');
  String get authError => _string(_ui, 'authError');
  String get dialogueSubmit => _string(_ui, 'dialogueSubmit');
  String get voiceStart => _string(_ui, 'voiceStart');
  String get voiceStop => _string(_ui, 'voiceStop');
  String get voiceListening => _string(_ui, 'voiceListening');
  String get voiceUnavailable => _string(_ui, 'voiceUnavailable');
  String get voiceNoSpeech => _string(_ui, 'voiceNoSpeech');
  String get dialogueRetry => _string(_ui, 'dialogueRetry');
  String get mapAddressUnknown => _string(_ui, 'mapAddressUnknown');
  String get notebook => _string(_ui, 'notebook');
  String get notebookEmpty => _string(_ui, 'notebookEmpty');
  String get myMeaning => _string(_ui, 'myMeaning');
  String get myRating => _string(_ui, 'myRating');
  String wordRating(WordRating rating) =>
      _string(_map(_ui, 'wordRatings'), rating.name);
  String get saveEntry => _string(_ui, 'saveEntry');
  String get cancel => _string(_ui, 'cancel');
  String get shiftReminder => _string(_ui, 'shiftReminder');
  String get journalTitle => _string(_ui, 'journalTitle');
  String get journalTooltip => _string(_ui, 'journalTooltip');
  String get chapterTitle => _string(_ui, 'chapterTitle');
  String get missionActive => _string(_ui, 'missionActive');
  String get missionCompleted => _string(_ui, 'missionCompleted');
  String get missionsComplete => _string(_ui, 'missionsComplete');
  String get missionCompletedNotice => _string(_ui, 'missionCompletedNotice');

  String missionTitle(String missionId) =>
      _string(_map(_map(_root, 'missions'), missionId), 'title');

  String missionDescription(String missionId) =>
      _string(_map(_map(_root, 'missions'), missionId), 'description');

  Map<String, String> get vocabulary =>
      _map(_root, 'vocabulary').cast<String, String>();

  String locationName(String locationId) {
    return _string(_location(locationId), 'name');
  }

  List<String> locationAddresses(String locationId) {
    final raw = _location(locationId)['addresses'];
    if (raw is! List) {
      return const [];
    }
    return raw.whereType<String>().where((a) => a.trim().isNotEmpty).toList();
  }

  String hotspotLabel(String locationId, String hotspotId) {
    return _string(_hotspot(locationId, hotspotId), 'label');
  }

  String? hotspotInspect(String locationId, String hotspotId) {
    return _hotspot(locationId, hotspotId)['inspect'] as String?;
  }

  String dialogueSpeaker(String dialogueId) {
    return _string(_dialogue(dialogueId), 'speaker');
  }

  String nodeText(String dialogueId, String nodeId) {
    return _string(_node(dialogueId, nodeId), 'text');
  }

  String? nodeSpeaker(String dialogueId, String nodeId) {
    return _node(dialogueId, nodeId)['speaker'] as String?;
  }

  String? nodeRetry(String dialogueId, String nodeId) {
    return _node(dialogueId, nodeId)['retry'] as String?;
  }

  Map<String, dynamic> _choice(
    String dialogueId,
    String nodeId,
    String choiceId,
  ) {
    final choices = _map(_node(dialogueId, nodeId), 'choices');
    final value = choices[choiceId];
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      return {'text': value};
    }
    throw StateError('Missing JSON choice "$choiceId"');
  }

  String choice(String dialogueId, String nodeId, String choiceId) {
    final choice = _choice(dialogueId, nodeId, choiceId);
    final russian = choice['ru'];
    return russian is String && russian.trim().isNotEmpty
        ? russian
        : _string(choice, 'text');
  }

  Map<String, dynamic> _location(String id) =>
      _map(_map(_root, 'locations'), id);

  Map<String, dynamic> _hotspot(String locationId, String hotspotId) {
    return _map(_map(_location(locationId), 'hotspots'), hotspotId);
  }

  Map<String, dynamic> _dialogue(String id) =>
      _map(_map(_root, 'dialogues'), id);

  Map<String, dynamic> _node(String dialogueId, String nodeId) {
    return _map(_map(_dialogue(dialogueId), 'nodes'), nodeId);
  }

  Map<String, dynamic> _map(Map<String, dynamic> parent, String key) {
    final value = parent[key];
    if (value is! Map<String, dynamic>) {
      throw StateError('Missing JSON object "$key"');
    }
    return value;
  }

  String _string(Map<String, dynamic> parent, String key) {
    final value = parent[key];
    if (value is! String || value.isEmpty) {
      throw StateError('Missing JSON string "$key"');
    }
    return value;
  }
}
