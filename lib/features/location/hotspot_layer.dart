import 'package:flutter_app/models/hotspot.dart';
import 'package:material_ui/material_ui.dart';

class HotspotLayer extends StatelessWidget {
  const HotspotLayer({
    super.key,
    required this.hotspots,
    required this.onActivate,
    this.enabled = true,
  });

  final List<Hotspot> hotspots;
  final ValueChanged<Hotspot> onActivate;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        return Stack(
          children: [
            for (final hotspot in hotspots)
              Positioned(
                left: hotspot.rect.left * width,
                top: hotspot.rect.top * height,
                width: hotspot.rect.width * width,
                height: hotspot.rect.height * height,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: enabled ? () => onActivate(hotspot) : null,
                    borderRadius: BorderRadius.circular(8),
                    child: Center(
                      child: Text(
                        hotspot.label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
