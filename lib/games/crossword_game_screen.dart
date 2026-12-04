import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_config.dart';
import '../models/games/crossword_data.dart';
import '../models/achievements/achievement_reward.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../config/app_routes.dart';
import '../providers/progress_providers.dart';
import '../providers/audio_providers.dart';
import '../widgets/games/crossword_grid_widget.dart';
import '../widgets/games/letter_dial_widget.dart';

class CrosswordGameScreen extends ConsumerStatefulWidget {
  final GameConfig game;

  const CrosswordGameScreen({super.key, required this.game});

  @override
  ConsumerState<CrosswordGameScreen> createState() =>
      _CrosswordGameScreenState();
}

class _CrosswordGameScreenState extends ConsumerState<CrosswordGameScreen> {
  late CrosswordData _crosswordData;

  int _currentLevelIndex = 0;
  int _wordsFoundInLevel = 0;
  bool _isTransitioning = false;
  bool _gameFinished = false;
  AchievementReward? _newAchievement;

  @override
  void initState() {
    super.initState();
    _crosswordData = CrosswordData.fromJson(widget.game.content);

    // Load saved progress for this game if available
    final progress = ref.read(progressProvider).value;
    final savedLevel = progress?.unlockedGameDifficulties[widget.game.id] ?? 0;
    _currentLevelIndex = min(savedLevel, _crosswordData.levels.length - 1);
  }

  CrosswordLevel get _currentLevel => _crosswordData.levels[_currentLevelIndex];

  void _onWordCompleted(String word) {
    if (_isTransitioning || _gameFinished) return;

    bool found = false;
    setState(() {
      for (var cw in _currentLevel.words) {
        if (!cw.revealed && cw.answer == word) {
          cw.revealed = true;
          _wordsFoundInLevel++;
          found = true;

          final item = _crosswordData.itemPool[word];
          if (item != null && item.audio.isNotEmpty) {
            ref.read(audioServiceProvider).speak(item.audio);
          } else {
            ref.read(audioServiceProvider).playSuccess();
          }
          break;
        }
      }
    });

    if (found) {
      if (_wordsFoundInLevel >= _currentLevel.words.length) {
        _onLevelComplete();
        _advanceToNextLevel();
      }
    } else {
      ref.read(audioServiceProvider).playFailure();
    }
  }

  void _onLevelComplete() {
    // Hook for future winning feedback effects (animations, sounds, etc.)
  }

  void _advanceToNextLevel() async {
    setState(() {
      _isTransitioning = true;
    });

    final winBonus = widget.game.content['winBonusPoints'] ?? 20;
    ref.read(progressProvider.notifier).addPoints(winBonus);

    // Save level progress
    final nextLevelNum = _currentLevelIndex + 1;
    final progress = ref.read(progressProvider).value;
    final previousSavedLevel = progress?.unlockedGameDifficulties[widget.game.id] ?? 0;

    await ref
        .read(progressProvider.notifier)
        .saveGameLevel(
      gameId: widget.game.id,
      levelIndex: nextLevelNum,
    );

    // If we just finished the last level AND it's the first time finishing it
    if (nextLevelNum == _crosswordData.levels.length && previousSavedLevel < nextLevelNum) {
      _newAchievement = CrosswordMasterMedal(widget.game.title);
    }

    // Short delay to allow the last word revelation to be seen
    await Future.delayed(AppDurations.settle);
    if (!mounted) return;

    if (_currentLevelIndex < _crosswordData.levels.length - 1) {
      setState(() {
        // Reset word revealed states for the level just completed,
        // BEFORE advancing the index (so _currentLevel still points at it)
        for (var w in _currentLevel.words) {
          w.revealed = false;
        }
        _currentLevelIndex++;
        _wordsFoundInLevel = 0;
        _isTransitioning = false;
      });
    } else {
      setState(() {
        _gameFinished = true;
      });
    }
  }

  void _showHints() {
    final words = [..._currentLevel.words]
      ..sort((a, b) {
        final an = a.number ?? 0;
        final bn = b.number ?? 0;
        if (an != bn) return an.compareTo(bn);
        return a.isHorizontal == b.isHorizontal ? 0 : (a.isHorizontal ? -1 : 1);
      });

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            shrinkWrap: true,
            children: [
              Text(
                UIStrings.hints,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final w in words)
                ListTile(
                  leading: CircleAvatar(
                    radius: 14,
                    child: Text('${w.number ?? ''}'),
                  ),
                  title: Text(
                    w.revealed ? w.answer : '_' * w.syllables.length,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(w.hint.isNotEmpty ? w.hint : '—'),
                  trailing: Icon(
                    w.isHorizontal ? Icons.arrow_forward : Icons.arrow_downward,
                    size: AppIconSizes.smPlus,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Row(
                      children: [
                        context.canSafelyPop
                            ? IconButton(
                                icon: const Icon(Icons.close, size: AppIconSizes.lg),
                                onPressed: () => context.exitToJourney(),
                                style: IconButton.styleFrom(
                                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh.withValues(alpha: AppOpacity.disabled),
                                ),
                              )
                            : const SizedBox(width: AppIconSizes.lg, height: AppIconSizes.lg),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHigh.withValues(alpha: AppOpacity.disabled),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Text(
                            UIStrings.levelProgress(
                              _currentLevel.levelNumber,
                              _crosswordData.levels.length,
                            ),
                            style: const TextStyle(
                              fontSize: AppFontSizes.lg,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.lightbulb_outline, size: AppIconSizes.mlPlus),
                          onPressed: _showHints,
                          style: IconButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh.withValues(alpha: AppOpacity.disabled),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Expanded(
                      flex: 3,
                      child: Center(
                        child: CrosswordGridWidget(
                          gridWidth: _currentLevel.gridWidth,
                          gridHeight: _currentLevel.gridHeight,
                          words: _currentLevel.words,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: LetterDialWidget(
                        letters: _currentLevel.dialLetters,
                        onWordCompleted: _onWordCompleted,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_gameFinished)
              Container(
                color: Theme.of(context).colorScheme.scrim.withValues(alpha: AppOpacity.emphasized),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        UIStrings.allLevelsCompleteTitle,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: AppFontSizes.headline,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        UIStrings.allLevelsCompleteBody,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: AppFontSizes.xxl,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ElevatedButton(
                        onPressed: () {
                          if (!context.isStandaloneDeepLink) {
                            context.exitToJourney(_newAchievement);
                          } else {
                            setState(() {
                              _gameFinished = false;
                              _currentLevelIndex = 0;
                              _wordsFoundInLevel = 0;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxl,
                            vertical: AppSpacing.md,
                          ),
                        ),
                        child: Text(!context.isStandaloneDeepLink ? UIStrings.backToJourney : UIStrings.playAgainLabel),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}