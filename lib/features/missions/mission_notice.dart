import 'dart:async';

import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/models/mission.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a short, non-blocking notice when a story mission is completed.
class MissionNoticeHost extends StatefulWidget {
  const MissionNoticeHost({required this.child, super.key});

  final Widget child;

  @override
  State<MissionNoticeHost> createState() => _MissionNoticeHostState();
}

class _MissionNoticeHostState extends State<MissionNoticeHost> {
  GameController? _game;
  final _queue = <Mission>[];
  Mission? _visible;
  Timer? _hide;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final game = GameScope.maybeOf(context);
    if (identical(game, _game)) return;
    _game?.removeListener(_onGame);
    _game = game;
    _game?.addListener(_onGame);
  }

  @override
  void dispose() {
    _game?.removeListener(_onGame);
    _hide?.cancel();
    super.dispose();
  }

  void _onGame() {
    final game = _game;
    if (game == null || !mounted) return;
    final notices = game.takeMissionNotices();
    if (notices.isEmpty) return;
    final audio = AudioScope.of(context);
    for (final _ in notices) {
      audio?.complete();
    }
    _queue.addAll(notices);
    if (_visible == null) _showNext();
  }

  void _showNext() {
    _hide?.cancel();
    if (_queue.isEmpty) {
      setState(() => _visible = null);
      return;
    }
    setState(() => _visible = _queue.removeAt(0));
    _hide = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) _showNext();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mission = _visible;
    final strings = AppStrings.isLoaded ? AppStrings.instance : null;
    return Stack(
      children: [
        widget.child,
        if (mission != null && strings != null)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 76,
            left: 16,
            right: 16,
            child: IgnorePointer(
              child: Material(
                color: const Color(0xFF252532),
                elevation: 4,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        strings.missionCompletedNotice,
                        style: const TextStyle(
                          color: Color(0xFFFFD7BF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.missionTitle(mission.id),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
