import 'package:flutter/gestures.dart';
import 'package:flutter_app/core/lesson_text.dart';
import 'package:flutter_app/features/notebook/word_editor.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the original typography and line breaks while making words tappable.
class DialogueLine extends StatefulWidget {
  const DialogueLine(this.text, {super.key});

  final String text;

  @override
  State<DialogueLine> createState() => _DialogueLineState();
}

class _DialogueLineState extends State<DialogueLine> {
  final _taps = <String, TapGestureRecognizer>{};

  void _clearTaps() {
    for (final tap in _taps.values) {
      tap.dispose();
    }
    _taps.clear();
  }

  @override
  void didUpdateWidget(DialogueLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _clearTaps();
  }

  @override
  void dispose() {
    _clearTaps();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    final text = widget.text;
    var offset = 0;
    for (final match in englishWordPattern.allMatches(text)) {
      if (offset < match.start) {
        spans.add(TextSpan(text: text.substring(offset, match.start)));
      }
      final word = match[0]!;
      final tap = _taps.putIfAbsent(
        word,
        () => TapGestureRecognizer()..onTap = () => editWord(context, word),
      );
      spans.add(TextSpan(text: word, recognizer: tap));
      offset = match.end;
    }
    if (offset < text.length) spans.add(TextSpan(text: text.substring(offset)));
    return Text.rich(
      TextSpan(children: spans),
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }
}
