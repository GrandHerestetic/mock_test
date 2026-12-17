import 'dart:ui';

import 'package:flutter_app/models/hotspot.dart';

/// A scene the player can stand in: background plus clickable [hotspots].
class GameLocation {
  const GameLocation({
    required this.id,
    required this.name,
    required this.backgroundColor,
    this.backgroundAsset,
    this.hotspots = const [],
    this.entryDialogueId,
    this.requiredFlag,
  });

  final String id;
  final String name;

  /// Fallback fill until a background image is added under assets/images/.
  final Color backgroundColor;
  final String? backgroundAsset;
  final List<Hotspot> hotspots;

  /// Dialogue started the first time the player enters this location.
  final String? entryDialogueId;

  /// If set, the location is hidden on the map until this flag is true.
  final String? requiredFlag;
}
