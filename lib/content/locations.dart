import 'dart:ui';

import 'package:flutter_app/content/dialogues/innkeeper.dart';
import 'package:flutter_app/content/dialogues/intro.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/models/hotspot.dart';
import 'package:flutter_app/models/location.dart';

List<GameLocation> get kLocations {
  final strings = AppStrings.instance;
  return [
    GameLocation(
      id: LocationIds.inn,
      name: strings.locationName(LocationIds.inn),
      backgroundColor: const Color(0xFF3D2A22),
      entryDialogueId: DialogueIds.intro,
      hotspots: [
        Hotspot(
          id: 'innkeeper',
          label: strings.hotspotLabel(LocationIds.inn, 'innkeeper'),
          rect: const Rect.fromLTWH(0.12, 0.38, 0.28, 0.42),
          action: HotspotAction.startDialogue,
          dialogueId: DialogueIds.innkeeper,
        ),
        Hotspot(
          id: 'notice',
          label: strings.hotspotLabel(LocationIds.inn, 'notice'),
          rect: const Rect.fromLTWH(0.62, 0.22, 0.26, 0.28),
          action: HotspotAction.inspect,
          inspectText: strings.hotspotInspect(LocationIds.inn, 'notice'),
        ),
      ],
    ),
    GameLocation(
      id: LocationIds.square,
      name: strings.locationName(LocationIds.square),
      backgroundColor: const Color(0xFF2A3340),
      requiredFlag: GameFlags.spokeToInnkeeper,
      hotspots: [
        Hotspot(
          id: 'back_to_inn',
          label: strings.hotspotLabel(LocationIds.square, 'back_to_inn'),
          rect: const Rect.fromLTWH(0.08, 0.72, 0.28, 0.16),
          action: HotspotAction.goToLocation,
          targetLocationId: LocationIds.inn,
        ),
      ],
    ),
  ];
}

List<Dialogue> get kDialogues => [
      introDialogue,
      innkeeperDialogue,
    ];

GameLocation locationById(String id) {
  return kLocations.firstWhere((location) => location.id == id);
}

Dialogue dialogueById(String id) {
  return kDialogues.firstWhere((dialogue) => dialogue.id == id);
}
