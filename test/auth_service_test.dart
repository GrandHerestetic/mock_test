import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/state/auth_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppStrings.load();
  });

  test('local first launch is first auth, next launch is not', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await LocalAuthService().ensureSignedIn();
    expect(first.isFirstAuth, isTrue);

    final second = await LocalAuthService().ensureSignedIn();
    expect(second.isFirstAuth, isFalse);
    expect(second.uid, first.uid);
  });

  test('local flag already set is a returning visit', () async {
    SharedPreferences.setMockInitialValues({
      LocalAuthService.loggedInKey: true,
      LocalAuthService.uidKey: 'already-here',
    });

    final session = await LocalAuthService().ensureSignedIn();
    expect(session.isFirstAuth, isFalse);
    expect(session.uid, 'already-here');
  });

  test('first ensureSignedIn is first auth', () async {
    final auth = FakeAuthService();

    final first = await auth.ensureSignedIn();
    expect(first.isFirstAuth, isTrue);
    expect(first.uid, isNotEmpty);

    final second = await auth.ensureSignedIn();
    expect(second.isFirstAuth, isFalse);
    expect(second.uid, first.uid);
  });

  test('existing uid is a returning visit', () async {
    final auth = FakeAuthService(existingUid: 'already-here');

    final session = await auth.ensureSignedIn();
    expect(session.isFirstAuth, isFalse);
    expect(session.uid, 'already-here');
  });

  test('first auth plays inn entry dialogue', () {
    final game = GameController(isFirstAuth: true);
    game.goToLocation(LocationIds.inn);
    expect(game.activeDialogue?.id, DialogueIds.intro);
  });

  test('returning player skips inn entry dialogue', () {
    final game = GameController(isFirstAuth: false);
    game.goToLocation(LocationIds.inn);
    expect(game.activeDialogue, isNull);
  });
}
