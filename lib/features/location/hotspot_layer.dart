import 'package:flutter_app/models/hotspot.dart';
import 'package:flutter_app/state/audio_service.dart';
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
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    enableFeedback: false,
                    onTap: enabled
                        ? context.withTapSound(() => onActivate(hotspot))
                        : null,
                    borderRadius: BorderRadius.circular(8),
                    child: hotspot.imageAsset != null
                        ? _ImageHotspot(hotspot: hotspot)
                        : Center(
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

class _ImageHotspot extends StatelessWidget {
  const _ImageHotspot({required this.hotspot});

  final Hotspot hotspot;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Image.asset(
            hotspot.imageAsset!,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
        Text(
          hotspot.label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Colors.white,
                shadows: const [
                  Shadow(blurRadius: 4, color: Colors.black87),
                ],
              ),
        ),
      ],
    );
  }
}
