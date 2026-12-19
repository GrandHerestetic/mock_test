enum WordRating { confident, unsure, incorrect }

class NotebookEntry {
  const NotebookEntry({required this.word, this.meaning = '', this.rating});

  final String word;
  final String meaning;
  final WordRating? rating;

  Map<String, Object?> toJson() => {
    'word': word,
    'meaning': meaning,
    'rating': rating?.name,
  };

  static NotebookEntry? fromJson(Object? value) {
    // Old snapshots stored a list of words and multi-word phrases.
    if (value is String) return NotebookEntry(word: value);
    if (value case {'word': String word}) {
      final meaning = value['meaning'];
      return NotebookEntry(
        word: word,
        meaning: meaning is String ? meaning : '',
        rating: WordRating.values.asNameMap()[value['rating']],
      );
    }
    return null;
  }
}
