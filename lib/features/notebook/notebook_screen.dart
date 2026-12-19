import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/features/notebook/rating_colors.dart';
import 'package:flutter_app/features/notebook/word_editor.dart';
import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

class NotebookScreen extends StatelessWidget {
  const NotebookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final strings = AppStrings.instance;
    final entries = game.notebookEntries;
    final theme = Theme.of(context);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (game.hasFlag(GameFlags.shiftAssigned))
                Card(
                  color: theme.colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.schedule),
                    title: Text(strings.shiftReminder),
                  ),
                ),
              if (entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    strings.notebookEmpty,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final entry in entries.reversed) ...[
                ListTile(
                  enableFeedback: false,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Text(
                    entry.word,
                    style: TextStyle(
                      color: entry.rating?.textColor(theme.brightness),
                    ),
                    semanticsLabel: switch (entry.rating) {
                      final rating? =>
                        '${entry.word}, ${strings.wordRating(rating)}',
                      null => null,
                    },
                  ),
                  subtitle: entry.meaning.isEmpty ? null : Text(entry.meaning),
                  trailing: const Icon(Icons.edit_outlined, size: 20),
                  onTap: () => editWord(context, entry.word),
                ),
                const Divider(height: 1),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
