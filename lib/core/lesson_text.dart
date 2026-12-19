/// Keep word boundaries so "already" never counts as "ready".
String normalizeLessonText(String text) => text
    .toLowerCase()
    .replaceAll('’', "'")
    .replaceAll(RegExp(r'[\s,.!?;:]+'), ' ')
    .trim();

bool containsPhrase(String normalized, String phrase) =>
    ' $normalized '.contains(' $phrase ');

/// Contractions are one word; phrases remain individually selectable.
final englishWordPattern = RegExp(r"[A-Za-z]+(?:['’][A-Za-z]+)*");
