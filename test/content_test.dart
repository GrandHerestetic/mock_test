import 'package:flutter_app/content/dialogues/innkeeper.dart';
import 'package:flutter_app/content/locations.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/models/hotspot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await AppStrings.load();
  });

  test('all player replies are in Russian', () {
    for (final dialogue in kDialogues) {
      for (final node in dialogue.nodes.values) {
        for (final choice in node.choices) {
          expect(choice.text, matches(RegExp('[А-Яа-яЁё]')));
          expect(choice.text, isNot(matches(RegExp('[A-Za-z]'))));
        }
      }
    }
  });

  test('starting location has innkeeper hotspot and lobby art', () {
    final inn = locationById(LocationIds.inn);

    expect(inn.hotspots, isNotEmpty);
    expect(inn.entryDialogueId, isNull);
    expect(inn.backgroundAsset, 'assets/images/inn_lobby.jpg');
    expect(
      inn.hotspots.map((h) => h.action),
      contains(HotspotAction.startDialogue),
    );
  });

  test('innkeeper dialogue has first- and return-visit button greetings', () {
    expect(innkeeperDialogue.start.id, 'greeting');
    expect(innkeeperDialogue.start.freeInput, isFalse);
    expect(innkeeperDialogue.node(innkeeperReturnNodeId).freeInput, isFalse);
    expect(innkeeperDialogue.node(innkeeperReturnNodeId).choices, isNotEmpty);
    expect(innkeeperDialogue.node('farewell').choices.single.endsDialogue, isTrue);
    expect(
      innkeeperDialogue.start.choices.map((c) => c.nextNodeId),
      isNot(contains('square')),
    );
    expect(
      innkeeperDialogue.node(innkeeperReturnNodeId).choices.map((c) => c.nextNodeId),
      contains('square'),
    );
    expect(
      innkeeperDialogue.node('square').choices.single.setFlag,
      GameFlags.heardAboutSquare,
    );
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

  test('cafe is address-only until foundCafe', () {
    expect(kLocations.map((l) => l.id), contains(LocationIds.cafe));

    final cafe = locationById(LocationIds.cafe);
    expect(cafe.addressOnly, isTrue);
    expect(cafe.requiredFlag, GameFlags.foundCafe);
    expect(cafe.addresses, isNotEmpty);
    expect(cafe.entryDialogueId, isNull);
    expect(cafe.backgroundAsset, 'assets/images/cafe_lobby.jpg');
    expect(
      cafe.hotspots.map((h) => h.id),
      ['manager'],
    );
  });

  test('manager dialogue is in kDialogues with freeInput nodes', () {
    expect(kDialogues.map((d) => d.id), contains(DialogueIds.manager));

    final manager = dialogueById(DialogueIds.manager);
    expect(manager.startNodeId, 'greeting');
    for (final nodeId in ['greeting', 'interview', 'hired']) {
      expect(manager.node(nodeId).freeInput, isTrue);
    }
  });
}
