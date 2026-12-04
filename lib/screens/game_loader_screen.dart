import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_routes.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../games/bubble_game_screen.dart';
import '../games/crossword_game_screen.dart';
import '../models/game_config.dart';
import '../models/journey.dart';
import '../repositories/content_repository.dart';

class GameLoaderScreen extends StatelessWidget {
  final String gameId;

  const GameLoaderScreen({super.key, required this.gameId});

  @override
  Widget build(BuildContext context) {
    final repo = ContentRepository();
    return FutureBuilder<Journey>(
      future: repo.getBundledJourney(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        }

        final journey = snapshot.data!;
        GameConfig? game;
        try {
          game = journey.games.firstWhere((g) => g.id == gameId);
        } catch (_) {
          game = null;
        }

        if (game == null) {
          return Scaffold(
            appBar: AppBar(title: const Text(UIStrings.errorTitle)),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    UIStrings.gameNotFound(gameId),
                    style: const TextStyle(fontSize: AppFontSizes.xl),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.journey),
                    child: const Text(UIStrings.goToHome),
                  ),
                ],
              ),
            ),
          );
        }

        if (game.type == 'crossword') {
          return CrosswordGameScreen(game: game);
        } else {
          return BubbleGameScreen(game: game);
        }
      },
    );
  }
}
