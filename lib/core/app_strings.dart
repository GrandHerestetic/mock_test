import 'dart:convert';

import 'package:flutter/services.dart';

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
  String get mapTitle => _string(_ui, 'mapTitle');
  String get mapPrompt => _string(_ui, 'mapPrompt');
  String get here => _string(_ui, 'here');
  String get mapTooltip => _string(_ui, 'mapTooltip');
  String get retry => _string(_ui, 'retry');
  String get authError => _string(_ui, 'authError');

  String locationName(String locationId) {
    return _string(_location(locationId), 'name');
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

  String choice(String dialogueId, String nodeId, String choiceId) {
    final choices = _map(_node(dialogueId, nodeId), 'choices');
    return _string(choices, choiceId);
  }

  Map<String, dynamic> _location(String id) => _map(_map(_root, 'locations'), id);

  Map<String, dynamic> _hotspot(String locationId, String hotspotId) {
    return _map(_map(_location(locationId), 'hotspots'), hotspotId);
  }

  Map<String, dynamic> _dialogue(String id) => _map(_map(_root, 'dialogues'), id);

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
