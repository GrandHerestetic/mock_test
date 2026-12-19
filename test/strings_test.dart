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
    expect(strings.mapTitle, isNotEmpty);
    expect(strings.dialogueSubmit, 'Сказать');
    expect(strings.locationName(LocationIds.inn), 'Отель');
    expect(strings.dialogueSpeaker(DialogueIds.innkeeper), 'Администратор');
    expect(strings.hotspotLabel(LocationIds.inn, 'innkeeper'), ' ');
    expect(
      strings.nodeText(DialogueIds.intro, 'arrive'),
      contains('the hotel'),
    );
    expect(
      strings.nodeText(DialogueIds.intro, 'hint'),
      contains('receptionist'),
    );
    expect(
      strings.choice(DialogueIds.innkeeper, 'greeting', 'none'),
      isNotEmpty,
    );
    expect(strings.journalTitle, 'Журнал');
    expect(strings.chapterTitle, isNotEmpty);
    expect(strings.missionCompletedNotice, 'Миссия выполнена');
    expect(strings.missionTitle('settle'), 'Освоиться в новом городе');
    expect(strings.missionDescription('shift'), isNotEmpty);
    expect(strings.missionsComplete, isNotEmpty);
  });
}
