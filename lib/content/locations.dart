import 'package:flutter_app/content/dialogues/innkeeper.dart';
import 'package:flutter_app/content/dialogues/intro.dart';
import 'package:flutter_app/content/dialogues/manager.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/models/hotspot.dart';
import 'package:flutter_app/models/location.dart';
import 'package:material_ui/material_ui.dart';

List<GameLocation> get kLocations {
  final strings = AppStrings.instance;
  return [
    GameLocation(
      id: LocationIds.inn,
      name: strings.locationName(LocationIds.inn),
      backgroundColor: Colors.transparent,
      backgroundAsset: 'assets/images/inn_lobby.jpg',
      mapRect: const Rect.fromLTWH(0.10, 0.52, 0.34, 0.30),
      mapIcon: Icons.hotel_rounded,
      hotspots: [
        Hotspot(
          id: 'innkeeper',
          label: strings.hotspotLabel(LocationIds.inn, 'innkeeper'),
          rect: const Rect.fromLTWH(0.28, 0.22, 0.52, 0.52),
          action: HotspotAction.startDialogue,
          dialogueId: DialogueIds.innkeeper,
        ),
      ],
    ),
    GameLocation(
      id: LocationIds.square,
      name: strings.locationName(LocationIds.square),
      backgroundColor: const Color(0xFF2A3340),
      backgroundAsset: 'assets/images/square.jpg',
      mapRect: const Rect.fromLTWH(0.54, 0.16, 0.34, 0.30),
      mapIcon: Icons.holiday_village,
      requiredFlag: GameFlags.heardAboutSquare,
      addresses: strings.locationAddresses(LocationIds.square),
      hotspots: [
        Hotspot(
          id: 'note',
          label: strings.hotspotLabel(LocationIds.square, 'note'),
          rect: const Rect.fromLTWH(0.30, 0.64, 0.26, 0.14),
          action: HotspotAction.inspect,
          inspectImage: 'assets/images/waiter_note.jpg',
        ),
        Hotspot(
          id: 'to_cafe',
          label: strings.hotspotLabel(LocationIds.square, 'to_cafe'),
          rect: const Rect.fromLTWH(0.68, 0.82, 0.28, 0.12),
          action: HotspotAction.goToLocation,
          targetLocationId: LocationIds.cafe,
          requiredFlag: GameFlags.foundCafe,
        ),
      ],
    ),
    GameLocation(
      id: LocationIds.cafe,
      name: strings.locationName(LocationIds.cafe),
      backgroundColor: const Color(0xFF3D2C29),
      backgroundAsset: 'assets/images/cafe_lobby.jpg',
      mapRect: const Rect.fromLTWH(0.32, 0.34, 0.34, 0.30),
      mapIcon: Icons.local_cafe,
      requiredFlag: GameFlags.foundCafe,
      addressOnly: true,
      addresses: strings.locationAddresses(LocationIds.cafe),
      hotspots: [
        Hotspot(
          id: 'manager',
          label: strings.hotspotLabel(LocationIds.cafe, 'manager'),
          rect: const Rect.fromLTWH(0.28, 0.22, 0.52, 0.52),
          action: HotspotAction.startDialogue,
          dialogueId: DialogueIds.manager,
        ),
      ],
    ),
  ];
}

List<Dialogue> get kDialogues => [
      introDialogue,
      innkeeperDialogue,
      managerDialogue,
    ];

GameLocation locationById(String id) {
  return kLocations.firstWhere((location) => location.id == id);
}

Dialogue dialogueById(String id) {
  return kDialogues.firstWhere((dialogue) => dialogue.id == id);
}
