import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/features/location/location_screen.dart';
import 'package:flutter_app/features/navigation/lesson_scaffold.dart';
import 'package:flutter_app/models/location.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Google Maps–like city palette.
abstract final class _GMap {
  static const land = Color(0xFFE8EAED);
  static const block = Color(0xFFF1F3F4);
  static const blockEdge = Color(0xFFDADCE0);
  static const street = Color(0xFFFFFFFF);
  static const avenue = Color(0xFFF8F9FA);
  static const park = Color(0xFFC8E6C9);
  static const parkEdge = Color(0xFFA5D6A7);
  static const water = Color(0xFFAAD3DF);
  static const waterEdge = Color(0xFF90CAF9);
  static const label = Color(0xFF5F6368);
  static const pin = Color(0xFFEA4335);
  static const pinSelected = Color(0xFF1A73E8);
  static const pinFace = Color(0xFFFFFFFF);
}

class LocationSelectScreen extends StatefulWidget {
  const LocationSelectScreen({super.key});

  @override
  State<LocationSelectScreen> createState() => _LocationSelectScreenState();
}

class _LocationSelectScreenState extends State<LocationSelectScreen> {
  static const _minScale = 0.5;
  static const _maxScale = 4.0;
  static const _zoomStep = 0.4;
  static const _mapScale = 2.2;

  final TransformationController _transform = TransformationController();
  final TextEditingController _searchController = TextEditingController();
  Size _viewport = Size.zero;
  bool _didCenter = false;

  Size get _mapSize => Size(
        _viewport.width * _mapScale,
        _viewport.height * _mapScale,
      );

  @override
  void dispose() {
    _transform.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openLocation(BuildContext context, GameLocation location) {
    AudioScope.of(context)?.tap();
    final game = GameScope.of(context);
    game.goToLocation(location.id);
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LocationScreen(),
      ),
    );
  }

  Future<void> _submitAddress(BuildContext context, String query) async {
    final game = GameScope.of(context);
    final match = game.searchMap(query);
    if (match == null) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.instance.mapAddressUnknown)),
      );
      return;
    }
    _searchController.clear();
    _focusLocation(match);
  }

  void _focusLocation(GameLocation location) {
    if (_viewport == Size.zero) {
      return;
    }
    final map = _mapSize;
    final rect = location.mapRect;
    final cx = (rect.left + rect.width / 2) * map.width;
    final cy = (rect.top + rect.height / 2) * map.height;
    _transform.value = Matrix4.identity()
      ..translate(_viewport.width / 2 - cx, _viewport.height / 2 - cy);
  }

  void _zoomBy(double factor, Size viewport) {
    final current = _transform.value.getMaxScaleOnAxis();
    final next = (current * factor).clamp(_minScale, _maxScale);
    final focal = Offset(viewport.width / 2, viewport.height / 2);
    final sceneFocal = _transform.toScene(focal);
    _transform.value = Matrix4.identity()
      ..translate(focal.dx, focal.dy)
      ..scale(next)
      ..translate(-sceneFocal.dx, -sceneFocal.dy);
  }

  void _resetView() {
    _transform.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);

    return LessonScaffold(
      title: AppStrings.instance.mapTitle,
      backgroundColor: _GMap.land,
      body: ListenableBuilder(
        listenable: game,
        builder: (context, _) {
          final locations = game.availableLocations;
          return LayoutBuilder(
            builder: (context, constraints) {
              final viewport = Size(
                constraints.maxWidth,
                constraints.maxHeight,
              );
              _viewport = viewport;
              final mapSize = Size(
                viewport.width * _mapScale,
                viewport.height * _mapScale,
              );
              if (!_didCenter && viewport != Size.zero) {
                _didCenter = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) {
                    return;
                  }
                  _focusLocation(game.location);
                });
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  InteractiveViewer(
                    transformationController: _transform,
                    minScale: _minScale,
                    maxScale: _maxScale,
                    constrained: false,
                    boundaryMargin: const EdgeInsets.all(280),
                    clipBehavior: Clip.hardEdge,
                    panEnabled: true,
                    scaleEnabled: true,
                    child: SizedBox(
                      width: mapSize.width,
                      height: mapSize.height,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const CustomPaint(
                            painter: _CityMapPainter(),
                            child: SizedBox.expand(),
                          ),
                          for (final location in locations)
                            Builder(
                              builder: (context) {
                                final rect = location.mapRect;
                                final cx =
                                    (rect.left + rect.width / 2) * mapSize.width;
                                final cy =
                                    (rect.top + rect.height / 2) * mapSize.height;
                                const pinWidth = 88.0;
                                return Positioned(
                                  left: cx - pinWidth / 2,
                                  top: cy - _MapBuildingPin.pinSize / 2,
                                  width: pinWidth,
                                  child: _MapBuildingPin(
                                    location: location,
                                    selected: location.id == game.locationId,
                                    onTap: () =>
                                        _openLocation(context, location),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 12,
                    child: _MapPromptBanner(
                      controller: _searchController,
                      hint: AppStrings.instance.mapPrompt,
                      onSubmitted: (query) => _submitAddress(context, query),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    width: 48,
                    child: _MapZoomControls(
                      onZoomIn: () => _zoomBy(1 + _zoomStep, viewport),
                      onZoomOut: () => _zoomBy(1 / (1 + _zoomStep), viewport),
                      onReset: _resetView,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _MapZoomControls extends StatelessWidget {
  const _MapZoomControls({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Zoom in',
            color: _GMap.label,
            enableFeedback: false,
            onPressed: context.withTapSound(onZoomIn),
            icon: const Icon(Icons.add),
          ),
          const Divider(height: 1),
          IconButton(
            tooltip: 'Zoom out',
            color: _GMap.label,
            enableFeedback: false,
            onPressed: context.withTapSound(onZoomOut),
            icon: const Icon(Icons.remove),
          ),
          const Divider(height: 1),
          IconButton(
            tooltip: 'Reset',
            color: _GMap.label,
            enableFeedback: false,
            onPressed: context.withTapSound(onReset),
            icon: const Icon(Icons.center_focus_strong),
          ),
        ],
      ),
    );
  }
}

class _MapPromptBanner extends StatelessWidget {
  const _MapPromptBanner({
    required this.controller,
    required this.hint,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(24),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.search, color: _GMap.label, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.search,
                onSubmitted: onSubmitted,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: const Color(0xFF202124),
                      fontWeight: FontWeight.w500,
                    ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: _GMap.label,
                        fontWeight: FontWeight.w500,
                      ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapBuildingPin extends StatelessWidget {
  const _MapBuildingPin({
    required this.location,
    required this.selected,
    required this.onTap,
  });

  final GameLocation location;
  final bool selected;
  final VoidCallback onTap;

  static const double pinSize = 22;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pinColor = selected ? _GMap.pinSelected : _GMap.pin;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: pinSize,
            height: pinSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _GMap.pinFace,
              shape: BoxShape.circle,
              border: Border.all(color: pinColor, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x44000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Icon(
              location.mapIcon,
              size: 11,
              color: pinColor,
            ),
          ),
          const SizedBox(height: 2),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 3,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    location.name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF202124),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (selected)
                    Text(
                      AppStrings.instance.here,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _GMap.pinSelected,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CityMapPainter extends CustomPainter {
  const _CityMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = _GMap.land);

    // City blocks (off-white parcels between streets).
    final blocks = <Rect>[
      Rect.fromLTWH(w * 0.02, h * 0.08, w * 0.28, h * 0.18),
      Rect.fromLTWH(w * 0.34, h * 0.06, w * 0.30, h * 0.16),
      Rect.fromLTWH(w * 0.68, h * 0.05, w * 0.30, h * 0.20),
      Rect.fromLTWH(w * 0.04, h * 0.32, w * 0.24, h * 0.22),
      Rect.fromLTWH(w * 0.34, h * 0.28, w * 0.28, h * 0.20),
      Rect.fromLTWH(w * 0.68, h * 0.30, w * 0.28, h * 0.18),
      Rect.fromLTWH(w * 0.04, h * 0.60, w * 0.30, h * 0.18),
      Rect.fromLTWH(w * 0.40, h * 0.54, w * 0.26, h * 0.20),
      Rect.fromLTWH(w * 0.72, h * 0.56, w * 0.24, h * 0.22),
      Rect.fromLTWH(w * 0.18, h * 0.82, w * 0.36, h * 0.14),
      Rect.fromLTWH(w * 0.60, h * 0.82, w * 0.36, h * 0.14),
    ];
    for (final block in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(block, const Radius.circular(2)),
        Paint()..color = _GMap.block,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(block, const Radius.circular(2)),
        Paint()
          ..color = _GMap.blockEdge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // Parks.
    _park(canvas, Rect.fromLTWH(w * 0.42, h * 0.10, w * 0.16, h * 0.10));
    _park(canvas, Rect.fromLTWH(w * 0.10, h * 0.44, w * 0.14, h * 0.12));
    _park(canvas, Rect.fromLTWH(w * 0.78, h * 0.38, w * 0.14, h * 0.10));

    // Water / river.
    final river = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.22, h * 0.66, w * 0.40, h * 0.74)
      ..quadraticBezierTo(w * 0.58, h * 0.82, w * 0.78, h * 0.70)
      ..quadraticBezierTo(w * 0.92, h * 0.64, w, h * 0.68)
      ..lineTo(w, h * 0.78)
      ..quadraticBezierTo(w * 0.88, h * 0.76, w * 0.72, h * 0.84)
      ..quadraticBezierTo(w * 0.52, h * 0.94, w * 0.34, h * 0.86)
      ..quadraticBezierTo(w * 0.16, h * 0.78, 0, h * 0.84)
      ..close();
    canvas.drawPath(river, Paint()..color = _GMap.water);
    canvas.drawPath(
      river,
      Paint()
        ..color = _GMap.waterEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final streetWidth = size.shortestSide * 0.016;
    Paint streetPaint() => Paint()
      ..color = _GMap.street
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = streetWidth;

    final avenuePaint = Paint()
      ..color = _GMap.avenue
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = size.shortestSide * 0.028;

    // Vertical streets
    for (final x in [0.32, 0.50, 0.66]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), streetPaint());
    }
    // Horizontal streets
    for (final y in [0.26, 0.50, 0.78]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y), streetPaint());
    }

    // Main avenue between tavern (SW) and square (NE).
    final mainRoad = Path()
      ..moveTo(w * 0.27, h * 0.68)
      ..cubicTo(w * 0.40, h * 0.52, w * 0.55, h * 0.40, w * 0.71, h * 0.30);
    canvas.drawPath(mainRoad, avenuePaint);
    canvas.drawPath(
      mainRoad,
      Paint()
        ..color = _GMap.street
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * 0.018
        ..strokeCap = StrokeCap.round,
    );

    // Soft lane dashes on main road.
    _dashed(
      canvas,
      mainRoad,
      Paint()
        ..color = const Color(0xFFE0E0E0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // Street labels.
    _label(canvas, 'Market St', Offset(w * 0.36, h * 0.48), -0.55);
    _label(canvas, 'River Rd', Offset(w * 0.52, h * 0.76), 0.12);
    _label(canvas, 'Gate Ave', Offset(w * 0.68, h * 0.28), -0.35);
  }

  void _park(Canvas canvas, Rect rect) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = _GMap.park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()
        ..color = _GMap.parkEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = (d + 7).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(d, end), paint);
        d += 14;
      }
    }
  }

  void _label(Canvas canvas, String text, Offset at, double angle) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: _GMap.label,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
