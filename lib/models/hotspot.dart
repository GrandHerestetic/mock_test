import 'dart:ui';

enum HotspotAction { goToLocation, startDialogue, inspect }

/// Clickable region on a location. [rect] is in 0..1 of the scene size.
class Hotspot {
  const Hotspot({
    required this.id,
    required this.label,
    required this.rect,
    required this.action,
    this.targetLocationId,
    this.dialogueId,
    this.inspectText,
    this.inspectImage,
    this.requiredFlag,
    this.imageAsset,
  });

  final String id;
  final String label;

  /// Normalized rectangle (left/top/width/height in 0..1).
  final Rect rect;
  final HotspotAction action;

  /// Used when [action] is [HotspotAction.goToLocation].
  final String? targetLocationId;

  /// Used when [action] is [HotspotAction.startDialogue].
  final String? dialogueId;

  /// Used when [action] is [HotspotAction.inspect].
  final String? inspectText;

  /// Optional inspect art shown instead of, or above, [inspectText].
  final String? inspectImage;

  /// If set, the hotspot is inactive until this flag is true.
  final String? requiredFlag;

  /// Optional character/prop art shown instead of a plain text chip.
  final String? imageAsset;
}
