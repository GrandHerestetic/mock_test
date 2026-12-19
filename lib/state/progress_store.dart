import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_app/models/notebook_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One local snapshot per player. Dialogue UI and retry lives are transient.
class ProgressStore {
  ProgressStore(this._prefs, String uid) : _key = 'game_progress.v1.$uid';

  final SharedPreferences _prefs;
  final String _key;
  Future<void> _pending = Future.value();

  ({List<String> flags, List<NotebookEntry> words, String? location}) read() {
    final raw = _prefs.get(_key);
    if (raw is String) {
      try {
        final data = jsonDecode(raw);
        if (data case {'flags': List flags, 'words': List words}) {
          return (
            flags: flags.whereType<String>().toList(),
            words: words
                .map(NotebookEntry.fromJson)
                .whereType<NotebookEntry>()
                .toList(),
            location: data['location'] is String
                ? data['location'] as String
                : null,
          );
        }
      } on FormatException {
        debugPrint('Invalid local game progress; starting a new lesson.');
      }
    }
    return (flags: <String>[], words: <NotebookEntry>[], location: null);
  }

  void save(Set<String> flags, Iterable<NotebookEntry> words, String location) {
    final snapshot = jsonEncode({
      'flags': flags.toList(),
      'words': words.map((entry) => entry.toJson()).toList(),
      'location': location,
    });
    // Write snapshots in order even when several choices are made quickly.
    _pending = _pending.then((_) async {
      try {
        if (!await _prefs.setString(_key, snapshot)) {
          debugPrint('Failed to save local game progress.');
        }
      } catch (error) {
        debugPrint('Failed to save local game progress: $error');
      }
    });
  }

  Future<void> flush() => _pending;
}
