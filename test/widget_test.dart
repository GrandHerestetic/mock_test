import 'package:flutter_app/app.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/features/dialogue/dialogue_line.dart';
import 'package:flutter_app/features/location/location_screen.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dialogue_tap.dart';
import 'fake_auth_service.dart';
import 'fake_sound_output.dart';

void main() {
  setUpAll(() async {
    await AppStrings.load();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    FakeAuthService? auth,
    FakeSoundOutput? output,
  }) async {
    await tester.pumpWidget(
      PointAndClickApp(
        authService: auth ?? FakeAuthService(),
        soundOutput: output ?? FakeSoundOutput(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
  }

  Finder rich(String text) => find.text(text, findRichText: true);

  Future<void> talkToCharacter(WidgetTester tester) async {
    final rect = tester.getRect(find.byType(LocationScreen));
    await tester.tapAt(Offset(rect.center.dx, rect.top + rect.height * 0.48));
    await tester.pumpAndSettle();
  }

  testWidgets('Map lists the starting location', (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.text(AppStrings.instance.mapTitle), findsOneWidget);
    expect(find.text('Отель'), findsOneWidget);
    expect(find.byIcon(Icons.hotel_rounded), findsOneWidget);
    expect(find.text('Площадь'), findsNothing);
    expect(find.text('Cafe'), findsNothing);
  });

  testWidgets('Tabs preserve the lesson, its draft and earned progress', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpApp(tester);
    final strings = AppStrings.instance;
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    expect(find.byTooltip(strings.courseLanguage), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'кафе');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tap('Cafe');
    await talkToCharacter(tester);
    await tester.enterText(find.byType(TextField), 'Я ищу работу');
    await tap(strings.dialogueSubmit);
    await tester.enterText(find.byType(TextField), 'Я готов');
    await tap(strings.vocabularyTab);
    expect(find.text(strings.notebookEmpty), findsOneWidget);
    await tap(strings.profileTab);
    expect(find.text(strings.progressTitle), findsOneWidget);
    await tap(strings.homeTab);
    expect(find.text('20%'), findsOneWidget);
    await tester.ensureVisible(find.text(strings.continueGame));
    await tap(strings.continueGame);
    expect(find.text('Я готов'), findsOneWidget);
    expect(
      find.text(strings.nodeText(DialogueIds.manager, 'interview')),
      findsOneWidget,
    );
    await tap(strings.dialogueSubmit);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets(
    'Only Save adds a word; notebook edits preserve the conversation',
    (tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final game = GameController(initialLocationId: LocationIds.cafe)
        ..startDialogue(DialogueIds.manager);
      addTearDown(game.dispose);
      await tester.pumpWidget(
        GameScope(
          controller: game,
          child: const MaterialApp(home: LocationScreen()),
        ),
      );
      final strings = AppStrings.instance;
      final line = game.activeNode!.text;
      Future<void> tap(String label) async {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await tester.enterText(find.byType(TextField), 'черновик');
      await tapWord(tester, line, 'job');
      expect(find.text('работа'), findsNothing);
      for (final (label, color) in [
        ('Уверен', const Color(0xFF58D68D)),
        ('Не уверен', const Color(0xFFFFD84D)),
        ('Неверно', const Color(0xFFFF7777)),
      ]) {
        final chip = tester.widget<ChoiceChip>(
          find.widgetWithText(ChoiceChip, label),
        );
        expect(chip.selectedColor, color);
      }
      await tester.enterText(find.byType(TextFormField), 'моя версия');
      await tap('Уверен');
      await tap(strings.cancel);
      expect(game.notebookEntries, isEmpty);

      await tapWord(tester, line, "We're");
      expect(find.text("We're"), findsOneWidget);
      await tap(strings.saveEntry);
      expect(game.notebookEntries.single.meaning, isEmpty);
      expect(game.notebookEntries.single.rating, isNull);
      expect(game.dialogueLives, AppConstants.dialogueLives);
      expect(game.activeNode!.text, line);
      expect(find.text('черновик'), findsOneWidget);

      await tap(strings.vocabularyTab);
      await tap("We're");
      await tester.enterText(find.byType(TextFormField), 'мы');
      await tap('Уверен');
      await tap(strings.saveEntry);
      expect(find.text('Уверен'), findsNothing);
      expect(
        tester.widget<Text>(find.text("We're")).style?.color,
        const Color(0xFF168044),
      );
      await tap("We're");
      await tap('Не уверен');
      await tap(strings.saveEntry);
      expect(find.text('мы'), findsOneWidget);
      expect(find.text('Не уверен'), findsNothing);
      expect(
        tester.widget<Text>(find.text("We're")).style?.color,
        const Color(0xFF896700),
      );
      await tap(strings.lessonsTab);
      await tapWord(tester, line, "We're");
      expect(find.text('мы'), findsOneWidget);
      await tap('Неверно');
      await tap(strings.saveEntry);
      await tap(strings.vocabularyTab);
      expect(find.text("We're"), findsOneWidget);
      expect(find.text('Неверно'), findsNothing);
      expect(
        tester.widget<Text>(find.text("We're")).style?.color,
        const Color(0xFFC62828),
      );
      expect(game.notebookEntries, hasLength(1));
    },
  );

  testWidgets('Only English words are selectable in a mixed line', (
    tester,
  ) async {
    const line = 'Идём по Market Street. We’re looking for a job!';
    final game = GameController();
    addTearDown(game.dispose);
    await tester.pumpWidget(
      GameScope(
        controller: game,
        child: const MaterialApp(home: Scaffold(body: DialogueLine(line))),
      ),
    );
    await tapWord(tester, line, 'Идём');
    expect(find.byType(AlertDialog), findsNothing);
    for (final word in ['Market', 'Street', 'We’re', 'looking', 'for', 'a']) {
      await tapWord(tester, line, word);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(word),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(AppStrings.instance.cancel));
      await tester.pumpAndSettle();
    }
    expect(game.notebookEntries, isEmpty);
  });

  testWidgets('Hotel plays one click per action and no extra loading chime', (
    WidgetTester tester,
  ) async {
    final output = FakeSoundOutput();
    await pumpApp(tester, output: output);
    expect(output.played, [UiSound.ready]);

    await tester.tap(find.text('Отель'));
    await tester.pumpAndSettle();
    expect(output.played, [UiSound.ready, UiSound.tap]);

    expect(
      rich(AppStrings.instance.nodeText(DialogueIds.innkeeper, 'greeting')),
      findsNothing,
    );

    await talkToCharacter(tester);

    expect(find.text('Администратор'), findsOneWidget);
    expect(output.played, [UiSound.ready, UiSound.tap, UiSound.tap]);
    expect(
      rich(AppStrings.instance.nodeText(DialogueIds.innkeeper, 'greeting')),
      findsOneWidget,
    );
    expect(
      rich(
        AppStrings.instance.choice(DialogueIds.innkeeper, 'greeting', 'none'),
      ),
      findsOneWidget,
    );
    expect(
      rich(
        AppStrings.instance.choice(
          DialogueIds.innkeeper,
          'greeting_again',
          'square',
        ),
      ),
      findsNothing,
    );
    await tester.tap(
      rich(
        AppStrings.instance.choice(DialogueIds.innkeeper, 'greeting', 'none'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Карта'));
    await tester.pumpAndSettle();
    expect(output.played, [
      UiSound.ready,
      UiSound.tap,
      UiSound.tap,
      UiSound.tap,
      UiSound.ready,
      UiSound.tap,
    ]);
  });

  testWidgets('Innkeeper square info unlocks the square but not cafe pin', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Отель'));
    await tester.pumpAndSettle();
    await talkToCharacter(tester);

    await tester.tap(
      rich(
        AppStrings.instance.choice(DialogueIds.innkeeper, 'greeting', 'none'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Карта'));
    await tester.pumpAndSettle();
    expect(find.text('Площадь'), findsNothing);

    await tester.tap(find.text('Отель'));
    await tester.pumpAndSettle();
    await talkToCharacter(tester);
    await tester.tap(
      rich(
        AppStrings.instance.choice(
          DialogueIds.innkeeper,
          'greeting_again',
          'square',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      rich(AppStrings.instance.nodeText(DialogueIds.innkeeper, 'square')),
      findsOneWidget,
    );
    await tester.tap(
      rich(
        AppStrings.instance.choice(DialogueIds.innkeeper, 'square', 'farewell'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      rich(
        AppStrings.instance.choice(DialogueIds.innkeeper, 'farewell', 'thanks'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Карта'));
    await tester.pumpAndSettle();

    expect(find.text('Площадь'), findsOneWidget);
    expect(find.text('Cafe'), findsNothing);
  });

  testWidgets(
    'Typing cafe address shows the pin without opening the location',
    (WidgetTester tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('Отель'));
      await tester.pumpAndSettle();
      await talkToCharacter(tester);
      await tester.tap(
        rich(
          AppStrings.instance.choice(DialogueIds.innkeeper, 'greeting', 'none'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Карта'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'кафе');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.instance.mapTitle), findsOneWidget);
      expect(find.text('Cafe'), findsOneWidget);
      expect(
        rich(AppStrings.instance.nodeText(DialogueIds.manager, 'greeting')),
        findsNothing,
      );

      await tester.tap(find.text('Cafe'));
      await tester.pumpAndSettle();
      expect(
        rich(AppStrings.instance.nodeText(DialogueIds.manager, 'greeting')),
        findsNothing,
      );

      await talkToCharacter(tester);
      expect(
        rich(AppStrings.instance.nodeText(DialogueIds.manager, 'greeting')),
        findsOneWidget,
      );
    },
  );

  testWidgets('Manager uses plain dialogue without hints or translations', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'cafe');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cafe'));
    await tester.pumpAndSettle();
    await talkToCharacter(tester);

    final greeting = AppStrings.instance.nodeText(
      DialogueIds.manager,
      'greeting',
    );
    expect(find.text(greeting), findsOneWidget);
    expect(find.textContaining('Он спрашивает'), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.decoration?.hintText, isNull);

    final retry = find.text("I didn't get it.");
    expect(retry, findsNothing);
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(retry, findsOneWidget);
    expect(
      tester.widget<Text>(retry).style,
      Theme.of(tester.element(retry)).textTheme.bodyLarge,
    );
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    await tapWord(tester, "I didn't get it.", "didn't");
    expect(find.text("didn't"), findsOneWidget);
    await tester.tap(find.text(AppStrings.instance.cancel));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    expect(retry, findsOneWidget);

    await tester.enterText(find.byType(TextField), 'I need a job');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(retry, findsNothing);
    expect(
      rich(AppStrings.instance.nodeText(DialogueIds.manager, 'interview')),
      findsOneWidget,
    );

    for (var i = 0; i < 2; i++) {
      await tester.enterText(find.byType(TextField), 'hello');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
    }
    final strings = AppStrings.instance;
    final excuse = rich(strings.nodeText(DialogueIds.manager, 'delivery'));
    expect(excuse, findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
    await tester.tap(
      find.text(strings.choice(DialogueIds.manager, 'delivery', 'bye')),
    );
    await tester.pumpAndSettle();
    expect(excuse, findsNothing);
  });

  testWidgets('Second inn visit uses the return greeting', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Отель'));
    await tester.pumpAndSettle();
    await talkToCharacter(tester);
    await tester.tap(
      rich(
        AppStrings.instance.choice(DialogueIds.innkeeper, 'greeting', 'none'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Карта'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отель'));
    await tester.pumpAndSettle();
    await talkToCharacter(tester);

    expect(
      rich(
        AppStrings.instance.nodeText(DialogueIds.innkeeper, 'greeting_again'),
      ),
      findsOneWidget,
    );
    expect(
      rich(
        AppStrings.instance.choice(
          DialogueIds.innkeeper,
          'greeting_again',
          'room',
        ),
      ),
      findsOneWidget,
    );
    expect(
      rich(
        AppStrings.instance.choice(
          DialogueIds.innkeeper,
          'greeting_again',
          'square',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Journal shows only the current mission and hides later goals', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpApp(tester);
    final strings = AppStrings.instance;

    await tester.tap(find.byTooltip(strings.journalTooltip));
    await tester.pumpAndSettle();
    expect(find.text(strings.journalTitle), findsOneWidget);
    expect(find.text(strings.missionTitle('settle')), findsOneWidget);
    expect(find.text(strings.missionTitle('direction')), findsNothing);
    expect(find.text(strings.missionTitle('workplace')), findsNothing);
    expect(find.text(strings.missionTitle('job')), findsNothing);
    expect(find.text(strings.missionTitle('shift')), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text(strings.homeTab));
    await tester.pumpAndSettle();
    expect(find.text(strings.missionTitle('settle')), findsOneWidget);
    expect(find.text(strings.missionDescription('settle')), findsOneWidget);
    await tester.ensureVisible(find.text(strings.continueGame));
    await tester.tap(find.text(strings.continueGame));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Отель'));
    await tester.pumpAndSettle();
    await talkToCharacter(tester);
    await tester.tap(
      rich(strings.choice(DialogueIds.innkeeper, 'greeting', 'none')),
    );
    await tester.pumpAndSettle();
    expect(find.text(strings.missionCompletedNotice), findsOneWidget);
    expect(find.text(strings.missionTitle('settle')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();
    expect(find.text(strings.missionCompletedNotice), findsNothing);

    await tester.tap(find.byTooltip('Карта'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(strings.journalTooltip));
    await tester.pumpAndSettle();
    expect(find.text(strings.missionTitle('direction')), findsOneWidget);
    expect(find.text(strings.missionTitle('settle')), findsOneWidget);
    expect(find.text(strings.missionCompleted), findsOneWidget);
    expect(find.text(strings.missionTitle('workplace')), findsNothing);
  });

  testWidgets(
    'Early cafe search completes that mission without revealing later ones',
    (tester) async {
      await pumpApp(tester);
      final strings = AppStrings.instance;
      await tester.enterText(find.byType(TextField), 'кафе');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text(strings.missionCompletedNotice), findsOneWidget);
      expect(find.text(strings.missionTitle('workplace')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pumpAndSettle();
      expect(find.text(strings.missionCompletedNotice), findsNothing);

      await tester.tap(find.byTooltip(strings.journalTooltip));
      await tester.pumpAndSettle();
      expect(find.text(strings.missionTitle('settle')), findsOneWidget);
      expect(find.text(strings.missionTitle('workplace')), findsOneWidget);
      expect(find.text(strings.missionTitle('direction')), findsNothing);
      expect(find.text(strings.missionTitle('job')), findsNothing);
    },
  );

  testWidgets('Saved missions restore without a completion notice', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'game_progress.v1.fake-uid':
          '{"flags":["spoke_to_innkeeper"],"words":[],"location":"inn"}',
    });
    await pumpApp(tester);
    final strings = AppStrings.instance;
    expect(find.text(strings.missionCompletedNotice), findsNothing);
    await tester.tap(find.text(strings.homeTab));
    await tester.pumpAndSettle();
    expect(find.text(strings.missionTitle('direction')), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
  });
}
