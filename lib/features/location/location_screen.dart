import 'package:flutter_app/features/dialogue/dialogue_overlay.dart';
import 'package:flutter_app/features/location/hotspot_layer.dart';
import 'package:flutter_app/features/navigation/lesson_scaffold.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:flutter_app/widgets/dim_scrim.dart';
import 'package:material_ui/material_ui.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final location = game.location;
    final blocked = game.activeDialogue != null || game.isInspecting;

    return LessonScaffold(
      title: location.name,
      showMapButton: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: location.backgroundColor),
          if (location.backgroundAsset != null)
            Positioned.fill(
              child: Image.asset(
                location.backgroundAsset!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
              ),
            ),
          HotspotLayer(
            hotspots: game.visibleHotspots,
            enabled: !blocked,
            onActivate: game.activateHotspot,
          ),
          if (game.isInspecting)
            Positioned.fill(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DimScrim(onTap: game.dismissInspect),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 360,
                          maxHeight: 560,
                        ),
                        child: game.inspectImage != null
                            ? GestureDetector(
                                onTap: game.dismissInspect,
                                child: Image.asset(
                                  game.inspectImage!,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.medium,
                                ),
                              )
                            : GestureDetector(
                                onTap: game.dismissInspect,
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Text(game.inspectText ?? ''),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (game.activeDialogue != null)
            const Positioned.fill(child: DialogueOverlay()),
        ],
      ),
    );
  }
}
