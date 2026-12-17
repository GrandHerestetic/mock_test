import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/features/dialogue/dialogue_overlay.dart';
import 'package:flutter_app/features/location/hotspot_layer.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:flutter_app/widgets/dim_scrim.dart';
import 'package:material_ui/material_ui.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final location = game.location;
    final blocked = game.activeDialogue != null || game.inspectText != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(location.name),
        leading: IconButton(
          tooltip: AppStrings.instance.mapTooltip,
          icon: const Icon(Icons.map_outlined),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: location.backgroundColor),
          HotspotLayer(
            hotspots: game.visibleHotspots,
            enabled: !blocked,
            onActivate: game.activateHotspot,
          ),
          if (game.inspectText != null)
            Positioned.fill(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DimScrim(onTap: game.dismissInspect),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(game.inspectText!),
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
