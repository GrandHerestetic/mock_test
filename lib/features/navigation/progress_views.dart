import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/models/game_flags.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final strings = AppStrings.instance;
    final progress = game.completedSteps / GameFlags.lessonSteps.length;
    final image = game.location.backgroundAsset;
    const orange = Color(0xFFFF6000);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              height: MediaQuery.sizeOf(context).height.clamp(540, 900) * 0.38,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color: const Color(0xFF3D2C29),
                image: image == null
                    ? null
                    : DecorationImage(
                        image: AssetImage(image),
                        fit: BoxFit.cover,
                        colorFilter: const ColorFilter.mode(
                          Color(0x66000000),
                          BlendMode.darken,
                        ),
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: orange,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'A1 · A2',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.beginner,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    game.location.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          color: orange,
                          backgroundColor: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _MissionCard(game: game),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                enableFeedback: false,
                backgroundColor: orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: context.withTapSound(onContinue),
              child: Text(strings.continueGame),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.game});

  final GameController game;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.instance;
    final current = game.currentMission;
    return Card(
      color: const Color(0xFFFFF4EC),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.chapterTitle,
              style: const TextStyle(
                color: Color(0xFFFF6000),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (current != null) ...[
              Text(
                strings.missionActive,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(
                strings.missionTitle(current.id),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(strings.missionDescription(current.id)),
            ] else
              Text(
                strings.missionsComplete,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final strings = AppStrings.instance;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFE2F3FF),
                child: Icon(
                  Icons.person_rounded,
                  color: Color(0xFF248EF2),
                  size: 54,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              strings.courseLanguage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            for (final (icon, label, count) in [
              (
                Icons.route_rounded,
                strings.completedSteps,
                game.completedSteps,
              ),
              (
                Icons.map_rounded,
                strings.openLocations,
                game.availableLocations.length,
              ),
              (
                Icons.book_rounded,
                strings.savedWords,
                game.notebookEntries.length,
              ),
            ])
              ListTile(
                leading: Icon(icon, color: const Color(0xFFFF6000)),
                title: Text(label),
                trailing: Text(
                  '$count',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            if (AudioScope.of(context) case final audio?) ...[
              const Divider(),
              SwitchListTile(
                enableFeedback: false,
                secondary: Icon(
                  audio.enabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  color: const Color(0xFFFF6000),
                ),
                title: Text(strings.interfaceSounds),
                value: audio.enabled,
                onChanged: audio.setEnabled,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
