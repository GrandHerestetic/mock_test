import 'dart:convert';

import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/models/notebook_entry.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:flutter_app/state/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppStrings.load();
  });

  test(
    'old notebook phrases survive migration without automatic meanings',
    () async {
      SharedPreferences.setMockInitialValues({
        'game_progress.v1.legacy': jsonEncode({
          'flags': [GameFlags.foundCafe, GameFlags.gotJob],
          'location': LocationIds.cafe,
          'words': ['job', 'JOB', 'looking for', 'customers'],
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final store = ProgressStore(prefs, 'legacy');
      final game = GameController(progressStore: store);
      expect(game.notebookEntries, hasLength(3));
      for (final entry in game.notebookEntries) {
        expect(entry.meaning, isEmpty);
        expect(entry.rating, isNull);
      }
      game.saveEntry(
        const NotebookEntry(word: 'customers', rating: WordRating.incorrect),
      );
      await store.flush();
      await prefs.reload();
      final restored = GameController(progressStore: store);
      expect(restored.entryFor('customers')?.rating, WordRating.incorrect);
      expect(restored.entryFor('looking for')?.word, 'looking for');
      expect(restored.entryFor('job')?.meaning, isEmpty);
      expect(restored.locationId, LocationIds.cafe);
      expect(restored.hasFlag(GameFlags.gotJob), isTrue);
    },
  );

  test('progress survives a restart and is isolated by player', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ProgressStore(prefs, 'first');
    final game = GameController(progressStore: store);
    game.startDialogue(DialogueIds.innkeeper);
    game.choose(game.activeNode!.choices.firstWhere((c) => c.endsDialogue));
    game.startDialogue(DialogueIds.innkeeper);
    game.choose(
      game.activeNode!.choices.firstWhere((c) => c.nextNodeId == 'square'),
    );
    game.choose(game.activeNode!.choices.single);
    game.searchMap('Main Street 24');
    game.goToLocation(LocationIds.cafe);
    game.startDialogue(DialogueIds.manager);
    game.submitDialogueInput('job');
    game.submitDialogueInput('ready');
    expect(game.notebookEntries, isEmpty);
    game.saveEntry(
      const NotebookEntry(word: "We're", rating: WordRating.unsure),
    );
    game.saveEntry(
      const NotebookEntry(
        word: 'we’re',
        meaning: 'мы',
        rating: WordRating.confident,
      ),
    );
    game.saveEntry(const NotebookEntry(word: 'still'));
    await store.flush();
    await prefs.reload();

    final restored = GameController(
      progressStore: ProgressStore(prefs, 'first'),
    );
    expect(restored.locationId, LocationIds.cafe);
    expect(restored.flags, game.flags);
    expect(restored.hasFlag(GameFlags.heardAboutSquare), isTrue);
    expect(restored.notebookEntries, hasLength(2));
    expect(restored.entryFor("WE'RE")?.meaning, 'мы');
    expect(restored.entryFor("we're")?.rating, WordRating.confident);
    expect(restored.entryFor('still')!.rating, isNull);
    expect(restored.activeDialogue, isNull);
    restored.startDialogue(DialogueIds.manager);
    expect(restored.activeNode?.id, 'hired');
    restored.submitDialogueInput('thanks');
    expect(restored.activeNode?.id, 'shift');
    expect(restored.notebookEntries, hasLength(2));

    final other = GameController(progressStore: ProgressStore(prefs, 'second'));
    expect(other.locationId, LocationIds.inn);
    expect(other.flags, isEmpty);
    expect(other.notebookEntries, isEmpty);
  });

  test(
    'missions follow flags, hide future goals and survive a restart',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ProgressStore(prefs, 'missions');
      final game = GameController(progressStore: store);

      expect(game.currentMission?.id, 'settle');
      expect(game.visibleMissions.map((mission) => mission.id), ['settle']);
      expect(game.completedSteps, 0);
      expect(game.takeMissionNotices(), isEmpty);

      game.searchMap('кафе');
      expect(game.currentMission?.id, 'settle');
      expect(game.visibleMissions.map((mission) => mission.id), [
        'settle',
        'workplace',
      ]);
      expect(game.completedMissions.map((mission) => mission.id), [
        'workplace',
      ]);
      expect(game.takeMissionNotices().map((mission) => mission.id), [
        'workplace',
      ]);
      expect(game.takeMissionNotices(), isEmpty);
      expect(game.completedSteps, 1);

      game.startDialogue(DialogueIds.innkeeper);
      game.choose(
        game.activeNode!.choices.firstWhere((choice) => choice.endsDialogue),
      );
      expect(game.currentMission?.id, 'direction');
      expect(game.takeMissionNotices().map((mission) => mission.id), [
        'settle',
      ]);

      await store.flush();
      await prefs.reload();
      final restored = GameController(progressStore: store);
      expect(restored.currentMission?.id, 'direction');
      expect(restored.completedMissions.map((mission) => mission.id), [
        'settle',
        'workplace',
      ]);
      expect(restored.takeMissionNotices(), isEmpty);
      expect(restored.completedSteps, 2);
    },
  );
}
