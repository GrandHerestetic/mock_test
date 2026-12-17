import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/features/location/location_screen.dart';
import 'package:flutter_app/models/location.dart';
import 'package:flutter_app/state/game_controller.dart';
import 'package:material_ui/material_ui.dart';

class LocationSelectScreen extends StatelessWidget {
  const LocationSelectScreen({super.key});

  Future<void> _openLocation(BuildContext context, GameLocation location) {
    final game = GameScope.of(context);
    game.goToLocation(location.id);
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LocationScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final locations = game.availableLocations;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.instance.mapTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            AppStrings.instance.mapPrompt,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          for (final location in locations)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _LocationCard(
                location: location,
                selected: location.id == game.locationId,
                onTap: () => _openLocation(context, location),
              ),
            ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.location,
    required this.selected,
    required this.onTap,
  });

  final GameLocation location;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: location.backgroundColor,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  location.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              if (selected)
                Text(
                  AppStrings.instance.here,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              const Icon(Icons.chevron_right, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}
