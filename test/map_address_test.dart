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

  test('unknown address returns null', () {
    final game = GameController(isFirstAuth: false);
    expect(game.findLocationByAddress('nowhere'), isNull);
  });

  test('hotel name and the cafe address reveal different pins', () {
    final game = GameController();
    expect(game.searchMap('Отель')?.id, LocationIds.inn);
    expect(game.hasFlag(GameFlags.foundCafe), isFalse);
    expect(game.searchMap('Hotel Trivago Main Street 24')?.id, LocationIds.cafe);
    expect(game.hasFlag(GameFlags.foundCafe), isTrue);
    expect(game.locationId, LocationIds.inn);
  });

  test('cafe is hidden until discovered via address search', () {
    final game = GameController(isFirstAuth: false);
    expect(
      game.availableLocations.any((l) => l.id == LocationIds.cafe),
      isFalse,
    );

    final match = game.findLocationByAddress('кафе');
    expect(match?.id, LocationIds.cafe);

    game.discoverLocation(LocationIds.cafe);
    expect(game.hasFlag(GameFlags.foundCafe), isTrue);
    expect(
      game.availableLocations.any((l) => l.id == LocationIds.cafe),
      isTrue,
    );
  });

  test('cafe name and english alias both match', () {
    final game = GameController(isFirstAuth: false);
    expect(game.findLocationByAddress('Cafe')?.id, LocationIds.cafe);
    expect(game.findLocationByAddress('trivago cafe')?.id, LocationIds.cafe);
  });
}
