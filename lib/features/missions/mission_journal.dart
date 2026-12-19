import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

const _orange = Color(0xFFFF6000);
const _ink = Color(0xFF252532);

class MissionJournalScreen extends StatelessWidget {
  const MissionJournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final strings = AppStrings.instance;
    final current = game.currentMission;
    final completed = game.completedMissions;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          enableFeedback: false,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: context.withTapSound(() => Navigator.of(context).pop()),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(strings.journalTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                strings.chapterTitle,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: _ink, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              if (current != null) ...[
                Text(
                  strings.missionActive,
                  style: const TextStyle(
                    color: _orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  color: const Color(0xFFFFF4EC),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.missionTitle(current.id),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.missionDescription(current.id),
                          style: const TextStyle(color: _ink, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else
                Text(
                  strings.missionsComplete,
                  style: const TextStyle(color: _ink, fontSize: 16),
                ),
              if (completed.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  strings.missionCompleted,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                for (final mission in completed)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF168044),
                    ),
                    title: Text(strings.missionTitle(mission.id)),
                    subtitle: Text(strings.missionDescription(mission.id)),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
