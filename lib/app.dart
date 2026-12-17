import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/theme.dart';
import 'package:flutter_app/features/map/location_select.dart';
import 'package:flutter_app/state/auth_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

class PointAndClickApp extends StatefulWidget {
  const PointAndClickApp({
    super.key,
    this.authService,
  });

  /// Tests inject a fake; the real app uses [LocalAuthService].
  final AuthService? authService;

  @override
  State<PointAndClickApp> createState() => _PointAndClickAppState();
}

class _PointAndClickAppState extends State<PointAndClickApp> {
  GameController? _controller;
  Object? _error;
  bool _loading = true;
  Map<String, dynamic>? _stringsJson;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _bootstrap({bool fromRetry = false}) async {
    if (fromRetry) {
      setState(() {
        _error = null;
        _loading = true;
      });
    }

    try {
      final strings = await AppStrings.ensureLoaded();
      final auth = widget.authService ?? LocalAuthService();
      final session = await auth.ensureSignedIn();
      if (!mounted) {
        return;
      }
      _controller?.dispose();
      setState(() {
        _stringsJson = strings.raw;
        _controller = GameController(isFirstAuth: session.isFirstAuth);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    final cached = _stringsJson;
    if (cached != null) {
      AppStrings.restore(cached);
    } else if (!AppStrings.isLoaded) {
      AppStrings.load().then((strings) {
        if (!mounted) {
          return;
        }
        setState(() => _stringsJson = strings.raw);
      });
    }
  }

  void _restoreStrings() {
    final cached = _stringsJson;
    if (cached != null) {
      AppStrings.restore(cached);
    }
  }

  @override
  Widget build(BuildContext context) {
    _restoreStrings();
    final stringsReady = AppStrings.isLoaded;
    if (!stringsReady && !_loading && _error == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || AppStrings.isLoaded) {
          return;
        }
        AppStrings.load().then((strings) {
          if (!mounted) {
            return;
          }
          setState(() => _stringsJson = strings.raw);
        });
      });
    }
    final app = MaterialApp(
      title: AppStrings.isLoaded ? AppStrings.instance.appTitle : 'Point and Click',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: _home,
    );
    final controller = _controller;
    if (controller == null) {
      return app;
    }
    return GameScope(controller: controller, child: app);
  }

  Widget get _home {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.isLoaded
                      ? AppStrings.instance.authError
                      : 'Не удалось загрузить текст игры. Попробуйте ещё раз.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => _bootstrap(fromRetry: true),
                  child: Text(
                    AppStrings.isLoaded ? AppStrings.instance.retry : 'Повторить',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (!AppStrings.isLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return const LocationSelectScreen();
  }
}
