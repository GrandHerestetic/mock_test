import 'package:flutter/services.dart';
import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/features/missions/mission_journal.dart';
import 'package:flutter_app/features/navigation/progress_views.dart';
import 'package:flutter_app/features/notebook/notebook_screen.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

enum _Tab { home, vocabulary, lessons, profile }

const _orange = Color(0xFFFF6000);
const _divider = Color(0xFFEAEAEF);
const _ink = Color(0xFF252532);

/// The map and its location routes together form the Lessons tab.
class LessonScaffold extends StatelessWidget {
  const LessonScaffold({
    super.key,
    required this.title,
    required this.body,
    this.showMapButton = false,
    this.backgroundColor,
  });

  final String title;
  final Widget body;
  final bool showMapButton;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _Header(title: title, showMapButton: showMapButton),
      body: body,
      bottomNavigationBar: _Tabs(
        current: _Tab.lessons,
        onSelect: (tab) {
          if (tab == _Tab.lessons) return;
          FocusScope.of(context).unfocus();
          // Cover the lesson with one route so its draft and map stay alive
          // and the dialogue can stop listening while it is off screen.
          Navigator.of(context).push(
            PageRouteBuilder<void>(
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (_, _, _) => _Sections(initial: tab),
            ),
          );
        },
      ),
    );
  }
}

class _Sections extends StatefulWidget {
  const _Sections({required this.initial});

  final _Tab initial;

  @override
  State<_Sections> createState() => _SectionsState();
}

class _SectionsState extends State<_Sections> {
  late _Tab _current = widget.initial;

  void _select(_Tab tab) {
    if (tab == _Tab.lessons) {
      Navigator.of(context).pop();
    } else {
      setState(() => _current = tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.instance;
    final (title, page) = switch (_current) {
      _Tab.home => (
        strings.courseLanguage,
        HomeView(onContinue: () => _select(_Tab.lessons)),
      ),
      _Tab.vocabulary => (strings.notebook, const NotebookScreen()),
      _Tab.profile => (strings.progressTitle, const ProfileView()),
      _Tab.lessons => throw StateError('Lessons is the underlying route'),
    };
    return Theme(
      data: ThemeData(
        colorSchemeSeed: _orange,
        scaffoldBackgroundColor: Colors.white,
      ),
      child: Scaffold(
        appBar: _Header(title: title),
        body: page,
        bottomNavigationBar: _Tabs(current: _current, onSelect: _select),
      ),
    );
  }
}

class _Header extends StatelessWidget implements PreferredSizeWidget {
  const _Header({required this.title, this.showMapButton = false});

  final String title;
  final bool showMapButton;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.instance;
    final steps = GameScope.of(context).completedSteps;
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      foregroundColor: _ink,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: preferredSize.height,
      titleSpacing: 18,
      shape: const Border(bottom: BorderSide(color: _divider)),
      title: Row(
        children: [
          Tooltip(
            message: strings.courseLanguage,
            child: Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _divider),
              ),
              child: const ClipOval(
                child: CustomPaint(painter: _FlagPainter()),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Center(
              child: showMapButton
                  ? Tooltip(
                      message: strings.mapTooltip,
                      child: TextButton.icon(
                        onPressed: context.withTapSound(
                          () => Navigator.of(context).pop(),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: _ink,
                          enableFeedback: false,
                        ),
                        icon: const Icon(Icons.map_outlined, size: 20),
                        label: Text(title, overflow: TextOverflow.ellipsis),
                      ),
                    )
                  : Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            enableFeedback: false,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            tooltip: strings.journalTooltip,
            onPressed: context.withTapSound(() {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MissionJournalScreen(),
                ),
              );
            }),
            icon: const Icon(Icons.menu_book_rounded),
          ),
          Tooltip(
            message: strings.completedSteps,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD7D7DC)),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 19)),
                  const SizedBox(width: 6),
                  Text('$steps', style: const TextStyle(fontSize: 18)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFC82C52);
    final stripe = size.height / 13;
    for (var i = 0; i < 13; i += 2) {
      canvas.drawRect(Rect.fromLTWH(0, i * stripe, size.width, stripe), paint);
    }
    paint.color = const Color(0xFF253E74);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width / 2, 7 * stripe), paint);
    paint.color = Colors.white;
    for (var row = 0; row < 5; row++) {
      for (var col = 0; col < 4; col++) {
        canvas.drawCircle(
          Offset(1.0 + col * 4 + (row % 2) * 2, 2 + row * 3.3),
          0.8,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_FlagPainter oldDelegate) => false;
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.current, required this.onSelect});

  final _Tab current;
  final ValueChanged<_Tab> onSelect;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.instance;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _divider)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: BottomNavigationBar(
          currentIndex: current.index,
          enableFeedback: false,
          onTap: (index) {
            if (index == current.index) return;
            AudioScope.of(context)?.tap();
            onSelect(_Tab.values[index]);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: _orange,
          unselectedItemColor: const Color(0xFF85858E),
          selectedFontSize: 14,
          unselectedFontSize: 14,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          iconSize: 26,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_rounded),
              label: strings.homeTab,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.book_rounded),
              label: strings.vocabularyTab,
              tooltip: strings.notebook,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.route_rounded),
              label: strings.lessonsTab,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_rounded),
              label: strings.profileTab,
            ),
          ],
        ),
      ),
    );
  }
}
