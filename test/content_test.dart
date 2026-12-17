import 'package:flutter_app/content/dialogues/innkeeper.dart';
import 'package:flutter_app/content/locations.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/hotspot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await AppStrings.load();
  });

  test('starting location has two hotspots and an entry dialogue', () {
    final inn = locationById(LocationIds.inn);

    expect(inn.hotspots, hasLength(2));
    expect(inn.entryDialogueId, DialogueIds.intro);
    expect(
      inn.hotspots.map((h) => h.action),
      containsAll([HotspotAction.startDialogue, HotspotAction.inspect]),
    );
  });

  test('sample innkeeper dialogue is a three-node graph', () {
    expect(innkeeperDialogue.nodes, hasLength(3));
    expect(innkeeperDialogue.start.id, 'greeting');
    expect(innkeeperDialogue.start.choices, isNotEmpty);
    expect(innkeeperDialogue.node('farewell').choices.single.endsDialogue, isTrue);
  });

  test('intro dialogue walks arrive → look → hint', () {
    final intro = dialogueById(DialogueIds.intro);
    expect(intro.nodes, hasLength(3));
    expect(intro.start.choices.single.nextNodeId, 'look');
    expect(
      intro.node('look').choices.map((c) => c.nextNodeId),
      contains('hint'),
    );
  });
}
