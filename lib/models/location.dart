import 'dart:ui';

import 'package:flutter_app/models/hotspot.dart';
import 'package:material_ui/material_ui.dart';

/// A scene the player can stand in: background plus clickable [hotspots].
class GameLocation {
  const GameLocation({
    required this.id,
    required this.name,
    required this.backgroundColor,
    required this.mapRect,
    required this.mapIcon,
    this.backgroundAsset,
    this.hotspots = const [],
    this.entryDialogueId,
    this.requiredFlag,
    this.addressOnly = false,
    this.addresses = const [],
  });

  final String id;
  final String name;

  /// Fallback fill until a background image is added under assets/images/.
  final Color backgroundColor;
  final String? backgroundAsset;
  final List<Hotspot> hotspots;

  /// Building pin on the world map; normalized 0..1 of the map size.
  final Rect mapRect;

  /// Placeholder building glyph until map art is added.
  final IconData mapIcon;

  /// Dialogue started the first time the player enters this location.
  final String? entryDialogueId;

  /// If set, the location is hidden on the map until this flag is true.
  final String? requiredFlag;

  /// When true, first access is via map address search (not a visible pin).
  final bool addressOnly;

  /// Search aliases (plus [name]) matched by map address search.
  final List<String> addresses;
}
