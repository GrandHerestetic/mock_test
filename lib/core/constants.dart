abstract final class AppConstants {
  static const String startLocationId = 'inn';

  /// Free-input NPC dialogues start with this many wrong-answer attempts.
  static const int dialogueLives = 3;
}

abstract final class LocationIds {
  static const String inn = 'inn';
  static const String square = 'square';
  static const String cafe = 'cafe';
}

abstract final class DialogueIds {
  static const String intro = 'intro';
  static const String innkeeper = 'innkeeper';
  static const String manager = 'manager';
}
