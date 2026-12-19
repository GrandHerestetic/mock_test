import 'dart:async';

import 'package:flutter_app/app.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/auth_service.dart';
import 'package:flutter_app/widgets/paw_loader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth_service.dart';
import 'fake_sound_output.dart';

class _RetryAuth extends FakeAuthService {
  final first = Completer<AuthSession>();

  @override
  Future<AuthSession> ensureSignedIn() =>
      first.isCompleted ? super.ensureSignedIn() : first.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppStrings.load());
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('loader animates until success; failed attempts do not chime', (
    tester,
  ) async {
    final auth = _RetryAuth();
    final output = FakeSoundOutput();
    final app = PointAndClickApp(authService: auth, soundOutput: output);
    await tester.pumpWidget(app);
    await tester.pump();
    final paws = find.byIcon(Icons.pets_rounded);
    expect(paws, findsNWidgets(4));
    final initial = tester.widget<Icon>(paws.first).color;
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<Icon>(paws.first).color, isNot(initial));
    auth.first.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(output.played, isEmpty);
    await tester.tap(find.text(AppStrings.instance.retry));
    await tester.pumpAndSettle();
    expect(find.byType(PawLoader), findsNothing);
    expect(output.played, [UiSound.tap, UiSound.ready]);
    expect(output.preparations, 1);
    await tester.pumpWidget(
      PointAndClickApp(authService: auth, soundOutput: output),
    );
    await tester.pumpAndSettle();
    expect(
      output.played.where((event) => event == UiSound.ready),
      hasLength(1),
    );
  });

  testWidgets('reduced motion keeps the paw trail still', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: PawLoader(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.text('Загружаем приключение…'), findsOneWidget);
    expect(find.byIcon(Icons.pets_rounded), findsNWidgets(4));
  });

  testWidgets('profile mute survives restart and applies before the chime', (
    tester,
  ) async {
    final strings = AppStrings.instance;
    final output = FakeSoundOutput();
    Future<void> launch() async {
      await tester.pumpWidget(
        PointAndClickApp(authService: FakeAuthService(), soundOutput: output),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await launch();
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.drag(find.byType(InteractiveViewer), const Offset(40, 40));
    await tester.pumpAndSettle();
    expect(output.played, [UiSound.ready]);
    await tap(strings.profileTab);
    expect(output.played, [UiSound.ready, UiSound.tap]);
    await tap(strings.interfaceSounds);
    expect(output.stops, 1);
    await tap(strings.lessonsTab);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await (await SharedPreferences.getInstance()).reload();
    await launch();
    await tap(strings.profileTab);
    expect(output.played, [UiSound.ready, UiSound.tap]);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
    await tap(strings.interfaceSounds);
    expect(output.played, [UiSound.ready, UiSound.tap, UiSound.tap]);
  });

  testWidgets('rapid clicks are coalesced and cancelling voice respects mute', (
    tester,
  ) async {
    final output = FakeSoundOutput();
    final audio = AudioService(
      await SharedPreferences.getInstance(),
      output: output,
    );
    addTearDown(audio.dispose);
    audio.tap();
    audio.tap();
    await tester.pump();
    audio.tap();
    await tester.pump(const Duration(milliseconds: 100));
    expect(output.played, [UiSound.tap]);
    audio.tap();
    await tester.pump();
    expect(output.played, hasLength(2));
    await audio.beforeRecording();
    audio.setEnabled(false);
    audio.afterRecording();
    audio.tap();
    await tester.pump();
    expect(output.played, hasLength(2));
  });

  testWidgets('game starts if audio cannot initialize', (tester) async {
    final output = FakeSoundOutput()..unavailable = true;
    await tester.pumpWidget(
      PointAndClickApp(authService: FakeAuthService(), soundOutput: output),
    );
    await tester.pumpAndSettle();
    expect(find.text('Отель'), findsOneWidget);
    expect(output.played, isEmpty);
  });
}
