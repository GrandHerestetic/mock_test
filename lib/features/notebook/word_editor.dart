import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/features/notebook/rating_colors.dart';
import 'package:flutter_app/models/notebook_entry.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

Future<void> editWord(BuildContext context, String word) async {
  AudioScope.of(context)?.tap();
  final game = GameScope.of(context);
  final entry = game.entryFor(word) ?? NotebookEntry(word: word);
  final result = await showDialog<NotebookEntry>(
    context: context,
    builder: (_) => _WordEditor(entry: entry),
  );
  if (result != null && context.mounted) game.saveEntry(result);
}

class _WordEditor extends StatefulWidget {
  const _WordEditor({required this.entry});

  final NotebookEntry entry;

  @override
  State<_WordEditor> createState() => _WordEditorState();
}

class _WordEditorState extends State<_WordEditor> {
  late String _meaning = widget.entry.meaning;
  late WordRating? _rating = widget.entry.rating;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.instance;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(widget.entry.word),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              initialValue: widget.entry.meaning,
              decoration: InputDecoration(
                labelText: strings.myMeaning,
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
              minLines: 1,
              onChanged: (value) => _meaning = value,
            ),
            const SizedBox(height: 20),
            Text(
              strings.myRating,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final rating in WordRating.values)
                  ChoiceChip(
                    label: Text(strings.wordRating(rating)),
                    labelStyle: const TextStyle(color: Colors.black87),
                    backgroundColor: rating.tint,
                    selectedColor: rating.color,
                    side: BorderSide(color: rating.color),
                    showCheckmark: true,
                    checkmarkColor: Colors.black87,
                    selected: _rating == rating,
                    onSelected: (selected) {
                      AudioScope.of(context)?.tap();
                      setState(() => _rating = selected ? rating : null);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(enableFeedback: false),
          onPressed: context.withTapSound(() => Navigator.pop(context)),
          child: Text(strings.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(enableFeedback: false),
          onPressed: context.withTapSound(
            () => Navigator.pop(
              context,
              NotebookEntry(
                word: widget.entry.word,
                meaning: _meaning.trim(),
                rating: _rating,
              ),
            ),
          ),
          child: Text(strings.saveEntry),
        ),
      ],
    );
  }
}
