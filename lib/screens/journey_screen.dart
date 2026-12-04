import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/app_routes.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../models/journey.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../providers/content_providers.dart';
import '../providers/progress_providers.dart';
import '../providers/shop_providers.dart';
import '../models/shop/shop_item.dart';
import '../widgets/journey/lesson_path.dart';
import '../widgets/journey/journey_banner.dart';
import 'profile_screen.dart';
import 'shop_screen.dart';

import '../models/game_config.dart';
import '../models/achievements/achievement_reward.dart';
import '../models/shop/default_item_ids.dart';
import '../providers/navigation_providers.dart';
import '../widgets/celebration/achievement_celebration_overlay.dart';

class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key});

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> {
  Future<void> _openLesson(Lesson lesson, Journey journey) async {
    await context.push(AppRoutes.lessonPath(lesson.id));
  }

  void _openGame(GameConfig game, Journey journey) async {
    final progress = ref.read(progressProvider).value;
    final hearts = progress?.ownedItemQuantities[DefaultItemIds.extraLife] ?? 0;

    if (game.requiresHearts && hearts <= 0) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text(UIStrings.noHeartsTitle),
              content: const Text(UIStrings.noHeartsContent),
              actions: [
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text(UIStrings.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    context.pop();
                    ref.read(mainNavigationProvider.notifier).state =
                        1; // Switch to Shop tab
                  },
                  child: const Text(UIStrings.goToShop),
                ),
              ],
            ),
      );
      return;
    }

    final result = await context.push<AchievementReward>(AppRoutes.gamePath(game.id));

    if (result != null && mounted) {
      _showAchievementCelebration(result);
    }
  }

  void _showAchievementCelebration(AchievementReward reward) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: UIStrings.celebrationBarrierLabel,
      barrierColor: AppColors.overlayDark,
      transitionDuration: AppDurations.medium,
      pageBuilder: (context, _, _) => AchievementCelebrationOverlay(
        gameTitle: reward.gameTitle,
        achievementLabel: reward.label,
        celebrationColor: reward.color,
        rewardWidget: Icon(
          reward.icon,
          color: reward.color,
          size: AppIconSizes.massive,
          shadows: [
            Shadow(
              color: AppColors.scrim,
              blurRadius: 15,
              offset: const Offset(0, 4),
            )
          ],
        ),
        onDismiss: () => context.pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final journeyAsync = ref.watch(journeyProvider);
    final progressAsync = ref.watch(progressProvider);
    final catalogAsync = ref.watch(shopCatalogProvider);
    final tabIndex = ref.watch(mainNavigationProvider);

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: tabIndex,
          children: [
            journeyAsync.when(
              data: (journey) => progressAsync.when(
                data: (progress) => catalogAsync.when(
                  data: (catalog) => _JourneyContent(
                    journey: journey,
                    progress: progress,
                    achievementCount: ref.read(progressServiceProvider).calculateAchievementCount(
                      journey: journey,
                      unlockedGameDifficulties: progress.unlockedGameDifficulties,
                    ),
                    catalog: catalog,
                    onTapLesson: (lesson) => _openLesson(lesson, journey),
                    onTapGame: (game) => _openGame(game, journey),
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) =>
                      Center(child: Text(UIStrings.errorLoadingCatalog(e))),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    Center(child: Text(UIStrings.errorLoadingProgress(e))),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text(UIStrings.errorLoadingLessons(e))),
            ),
            const ShopScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (i) =>
            ref.read(mainNavigationProvider.notifier).state = i,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            label: UIStrings.journeyLabel,
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            label: UIStrings.shopTitle,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: UIStrings.profileTitle,
          ),
        ],
      ),
    );
  }
}

class _JourneyContent extends ConsumerWidget {
  final Journey journey;
  final LocalProgress progress;
  final int achievementCount;
  final List<ShopItem> catalog;
  final void Function(Lesson lesson) onTapLesson;
  final void Function(GameConfig game) onTapGame;

  const _JourneyContent({
    required this.journey,
    required this.progress,
    required this.achievementCount,
    required this.catalog,
    required this.onTapLesson,
    required this.onTapGame,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        JourneyBanner(
          progress: progress,
          catalog: catalog,
          achievementCount: achievementCount,
          onTapGems: () =>
              ref.read(mainNavigationProvider.notifier).state = 1,
          onTapAchievements: () => context.push(AppRoutes.achievements),
          onTapProfile: () =>
              ref.read(mainNavigationProvider.notifier).state = 2,
        ),
        Expanded(
          child: LessonPath(
            lessons: journey.activeLessons,
            games: journey.games,
            unlockedIds: progress.unlockedLessonIds,
            completedIds: progress.completedLessonIds,
            completedSectionIds: progress.completedSectionIds,
            onTapLesson: onTapLesson,
            onTapGame: onTapGame,
          ),
        ),
      ],
    );
  }
}
