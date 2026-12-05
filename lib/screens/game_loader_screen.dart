import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../games/bubble_game_screen.dart';
import '../games/crossword_game_screen.dart';
import '../models/game_config.dart';
import '../providers/content_providers.dart';
import 'journey_screen.dart';

class GameLoaderScreen extends ConsumerWidget {
  final String gameId;

  const GameLoaderScreen({super.key, required this.gameId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journeyAsync = ref.watch(journeyProvider);

    return journeyAsync.when(
      loading: () => Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      error: (_, _) => const JourneyScreen(),
      data: (journey) {
        GameConfig? game;
        try {
          game = journey.games.firstWhere((g) => g.id == gameId);
        } catch (_) {
          game = null;
        }

        if (game == null) {
          return const JourneyScreen();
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
