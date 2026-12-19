import 'package:flutter_app/content/dialogues/innkeeper.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await AppStrings.load();
  });

  test('button choice advances the innkeeper dialogue', () {
    final game = GameController(isFirstAuth: false);
    game.startDialogue(DialogueIds.innkeeper);

    expect(game.activeNode?.id, 'greeting');
    expect(
      game.activeNode!.choices.map((c) => c.nextNodeId),
      isNot(contains('square')),
    );
    final about = game.activeNode!.choices.firstWhere((c) => c.nextNodeId == 'about');
    game.choose(about);
    expect(game.activeNode?.id, 'about');
  });

  test('second visit starts at greeting_again with room option', () {
    final game = GameController(isFirstAuth: false);
    game.startDialogue(DialogueIds.innkeeper);
    final none = game.activeNode!.choices.firstWhere((c) => c.endsDialogue);
    game.choose(none);
    expect(game.hasFlag(GameFlags.spokeToInnkeeper), isTrue);

    game.startDialogue(DialogueIds.innkeeper);
    expect(game.activeNode?.id, innkeeperReturnNodeId);

    final room = game.activeNode!.choices.firstWhere((c) => c.nextNodeId == 'room');
    game.choose(room);
    expect(game.activeNode?.id, 'room');
  });

  test('hearing about the square unlocks it; cafe needs foundCafe', () {
    final game = GameController(isFirstAuth: false);
    expect(
      game.availableLocations.map((l) => l.id),
      isNot(contains(LocationIds.square)),
    );
    expect(
      game.availableLocations.map((l) => l.id),
      isNot(contains(LocationIds.cafe)),
    );

    game.startDialogue(DialogueIds.innkeeper);
    final none = game.activeNode!.choices.firstWhere((c) => c.endsDialogue);
    game.choose(none);

    expect(
      game.availableLocations.map((l) => l.id),
      isNot(contains(LocationIds.square)),
    );

    game.startDialogue(DialogueIds.innkeeper);
    expect(game.activeNode?.id, innkeeperReturnNodeId);
    expect(
      game.activeNode!.choices.map((c) => c.nextNodeId),
      contains('square'),
    );
    final square = game.activeNode!.choices.firstWhere((c) => c.nextNodeId == 'square');
    game.choose(square);
    expect(game.activeNode?.id, 'square');
    game.choose(game.activeNode!.choices.single);
    expect(game.hasFlag(GameFlags.heardAboutSquare), isTrue);

    expect(
      game.availableLocations.map((l) => l.id),
      contains(LocationIds.square),
    );
    expect(
      game.availableLocations.map((l) => l.id),
      isNot(contains(LocationIds.cafe)),
    );

    game.discoverLocation(LocationIds.cafe);
    expect(
      game.availableLocations.map((l) => l.id),
      contains(LocationIds.cafe),
    );
  });

  test('manager accepts Russian replies and distinguishes a refusal', () {
    final game = GameController(isFirstAuth: false);
    game.startDialogue(DialogueIds.manager);
    game.submitDialogueInput('Извините, я ошибся. До свидания!');
    expect(game.activeDialogue, isNull);

    game.startDialogue(DialogueIds.manager);
    game.submitDialogueInput('Да, я ищу работу.');
    expect(game.activeNode?.id, 'interview');
    game.submitDialogueInput('Я не готов.');
    expect(game.hasFlag(GameFlags.gotJob), isFalse);
    game.submitDialogueInput('Я готова!');
    expect(game.activeNode?.id, 'hired');
    game.submitDialogueInput('Большое спасибо!');
    expect(game.activeNode?.id, 'shift');
    expect(game.activeNode!.choices.single.text, 'Увидимся в кафе в восемь!');
  });

  test('manager freeInput keywords set gotJob', () {
    final game = GameController(isFirstAuth: false);
    game.startDialogue(DialogueIds.manager);

    game.submitDialogueInput('job');
    expect(game.activeNode?.id, 'interview');
    expect(game.hasFlag(GameFlags.gotJob), isFalse);

    game.submitDialogueInput('ready');
    expect(game.activeNode?.id, 'hired');
    expect(game.hasFlag(GameFlags.gotJob), isTrue);
  });

  test('manager excuses himself after three misses and waits for goodbye', () {
    final game = GameController(isFirstAuth: false);
    game.startDialogue(DialogueIds.manager);
    expect(game.dialogueLives, AppConstants.dialogueLives);

    game.submitDialogueInput('zzz');
    expect(game.dialogueLives, 2);
    expect(game.activeDialogue, isNotNull);
    expect(game.awaitingRetry, isTrue);

    game.submitDialogueInput('zzz');
    expect(game.dialogueLives, 1);

    game.submitDialogueInput('zzz');
    expect(game.dialogueLives, 0);
    expect(game.awaitingRetry, isFalse);
    expect(game.activeNode?.id, 'customers');
    expect(game.activeNode!.freeInput, isFalse);
    game.submitDialogueInput('job');
    expect(game.activeNode?.id, 'customers');
    game.choose(game.activeNode!.choices.single);
    expect(game.activeDialogue, isNull);
    expect(game.hasFlag(GameFlags.gotJob), isFalse);

    game.startDialogue(DialogueIds.manager);
    expect(game.activeNode?.id, 'greeting');
    expect(game.dialogueLives, AppConstants.dialogueLives);
  });

  test('leaving during an interview or after hiring preserves job progress', () {
    final game = GameController(isFirstAuth: false);
    for (final hired in [false, true]) {
      game.startDialogue(DialogueIds.manager);
      game.submitDialogueInput('job');
      if (hired) game.submitDialogueInput('ready');
      for (var i = 0; i < AppConstants.dialogueLives; i++) {
        game.submitDialogueInput('zzz');
      }
      expect(game.activeNode?.id, hired ? 'kitchen' : 'delivery');
      game.choose(game.activeNode!.choices.single);
      expect(game.activeDialogue, isNull);
      expect(game.hasFlag(GameFlags.gotJob), hired);
      expect(game.hasFlag(GameFlags.shiftAssigned), isFalse);
    }
    game.startDialogue(DialogueIds.manager);
    expect(game.activeNode?.id, 'hired');
  });
}
