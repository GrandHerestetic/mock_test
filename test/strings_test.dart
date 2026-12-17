import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await AppStrings.load();
  });

  test('JSON provides UI and story strings', () {
    final strings = AppStrings.instance;
    expect(strings.mapTitle, 'Карта');
    expect(strings.locationName(LocationIds.inn), 'Таверна');
    expect(strings.hotspotLabel(LocationIds.inn, 'innkeeper'), 'Хозяйка');
    expect(
      strings.nodeText(DialogueIds.intro, 'arrive'),
      contains('таверну'),
    );
    expect(strings.choice(DialogueIds.innkeeper, 'greeting', 'none'), 'Пока ничего.');
  });
}
