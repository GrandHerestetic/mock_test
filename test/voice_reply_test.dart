import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/features/location/location_screen.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

import 'dialogue_tap.dart';
import 'fake_sound_output.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppStrings.load());

  testWidgets(
    'voice replies submit only final speech in the current dialogue',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final output = FakeSoundOutput();
      final audio = AudioService(
        await SharedPreferences.getInstance(),
        output: output,
      );
      addTearDown(audio.dispose);
      const channel = MethodChannel('plugin.csdcorp.com/speech_to_text');
      final messenger = tester.binding.defaultBinaryMessenger;
      var allowed = false;
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'initialize' => allowed,
          'listen' => true,
          _ => null,
        };
      });

      Future<void> emit(String method, String value) async {
        await messenger.handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(MethodCall(method, value)),
          null,
        );
        await tester.pumpAndSettle();
      }

      Future<void> speech(String text, {bool finalResult = true}) {
        final result = SpeechRecognitionResult.init([
          SpeechRecognitionWords(text, null, 1),
        ], finalResult ? ResultType.finalResult : ResultType.partial);
        return emit('textRecognition', jsonEncode(result));
      }

      final game = GameController(initialLocationId: LocationIds.cafe)
        ..startDialogue(DialogueIds.manager);
      addTearDown(game.dispose);
      await tester.pumpWidget(
        AudioScope(
          audio: audio,
          child: GameScope(
            controller: game,
            child: const MaterialApp(home: LocationScreen()),
          ),
        ),
      );
      final strings = AppStrings.instance;
      final field = find.byType(TextField);
      final mic = find.byTooltip(strings.voiceStart);
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      expect(calls, isEmpty);
      await tester.enterText(field, 'draft');
      await tap(mic);
      expect(find.text(strings.voiceUnavailable), findsOneWidget);
      expect(find.text('draft'), findsOneWidget);
      expect(game.dialogueLives, AppConstants.dialogueLives);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      allowed = true;
      await tap(mic);
      expect(output.stops, 2);
      audio.tap();
      await tester.pump();
      expect(output.played, isEmpty);
      expect(calls.last.method, 'listen');
      expect(calls.last.arguments['localeId'], 'ru_RU');
      await emit('notifyStatus', 'listening');
      await speech('работа', finalResult: false);
      expect(find.text('работа'), findsOneWidget);
      expect(game.activeNode?.id, 'greeting');
      await emit(
        'notifyError',
        '{"errorMsg":"error_no_match","permanent":false}',
      );
      expect(find.text(strings.voiceNoSpeech), findsOneWidget);
      audio.tap();
      await tester.pump();
      expect(output.played, [UiSound.tap]);
      expect(find.text('draft'), findsOneWidget);
      expect(game.dialogueLives, AppConstants.dialogueLives);

      await tap(mic);
      await tap(find.byTooltip(strings.voiceStop));
      expect(calls.last.method, 'stop');
      await speech('Я ищу работу.');
      audio.tap();
      await tester.pump();
      expect(output.played, hasLength(2));
      expect(game.activeNode?.id, 'interview');
      expect(game.dialogueLives, AppConstants.dialogueLives);
      expect(calls.where((call) => call.method == 'initialize'), hasLength(2));

      await tester.enterText(field, 'черновик');
      await tap(mic);
      await speech('готов', finalResult: false);
      await tapWord(tester, game.activeNode!.text, 'tomorrow');
      expect(output.played, hasLength(2));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(calls.last.method, 'cancel');
      await speech('Я готов.');
      await tap(find.text(strings.cancel));
      expect(output.played, hasLength(3));
      expect(game.activeNode?.id, 'interview');
      expect(game.dialogueLives, AppConstants.dialogueLives);
      expect(find.text('черновик'), findsOneWidget);

      await tap(mic);
      await tap(find.text(strings.vocabularyTab));
      expect(find.text(strings.notebook), findsOneWidget);
      expect(calls.last.method, 'cancel');
      await speech('Я готов.');
      expect(game.activeNode?.id, 'interview');
      await tap(find.text(strings.lessonsTab));
      await tester.enterText(field, 'Я готова!');
      await tap(find.text(strings.dialogueSubmit));
      expect(game.activeNode?.id, 'hired');
    },
  );
}
