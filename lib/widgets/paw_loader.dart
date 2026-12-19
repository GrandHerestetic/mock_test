import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class PawLoader extends StatefulWidget {
  const PawLoader({super.key});

  @override
  State<PawLoader> createState() => _PawLoaderState();
}

class _PawLoaderState extends State<PawLoader>
    with SingleTickerProviderStateMixin {
  late final _steps = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _steps.value = 0.8;
    } else if (!_steps.isAnimating) {
      _steps.repeat();
    }
  }

  @override
  void dispose() {
    _steps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6E8),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: _steps,
                    builder: (context, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 4; i++) _paw(i, _steps.value),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // The loader must render before the strings bundle is available.
                const Text(
                  'Загружаем приключение…',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF66422F),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _paw(int index, double time) {
    final appear = ((time - index * 0.18) / 0.15).clamp(0.0, 1.0);
    final fade = ((1 - time) / 0.16).clamp(0.0, 1.0);
    final weight = appear * fade;
    return Transform.translate(
      offset: Offset(0, index.isEven ? 7 : -7),
      child: Transform.rotate(
        angle: math.pi / 2 + (index.isEven ? -0.18 : 0.18),
        child: SizedBox.square(
          dimension: 42,
          child: Icon(
            Icons.pets_rounded,
            size: 26 + 6 * weight,
            color: Color.lerp(
              const Color(0xFFF4DEC6),
              const Color(0xFFDE722C),
              weight,
            ),
          ),
        ),
      ),
    );
  }
}
