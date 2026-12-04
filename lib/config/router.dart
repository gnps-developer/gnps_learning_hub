import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import '../screens/splash_screen.dart';
import '../screens/journey_screen.dart';
import '../screens/intro_screen.dart';
import '../screens/shop_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/goal_setup_screen.dart';
import '../screens/achievements_screen.dart';
import '../screens/streak_screen.dart';
import '../screens/attributions_screen.dart';
import '../screens/avatar_customization_screen.dart';
import '../screens/avatar_selection_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/game_loader_screen.dart';
import '../screens/lesson_loader_screen.dart';
import '../tools/content_debug_screen.dart';
import '../tools/tracing_checkpoint_recorder_screen.dart';
import '../providers/progress_providers.dart';

export 'app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    errorBuilder: (context, state) => const JourneyScreen(),
    redirect: (context, state) {
      final progress = ref.read(progressProvider).value;
      if (progress == null) return null;

      final hasCompletedOnboarding = progress.hasCompletedOnboarding;
      final location = state.matchedLocation;

      final isOnboardingRoute = location == AppRoutes.intro ||
          location == AppRoutes.goalSetup ||
          location == AppRoutes.avatarSelection;

      final isContentRoute = AppRoutes.isAllowedAnonymousDeepLink(location);

      // 1. If onboarding is complete, prevent accessing onboarding screens
      if (hasCompletedOnboarding && isOnboardingRoute) {
        return AppRoutes.journey;
      }

      // 2. If onboarding is incomplete, prevent accessing main app screens
      if (!hasCompletedOnboarding &&
          !isOnboardingRoute &&
          !isContentRoute &&
          location != AppRoutes.splash) {
        return AppRoutes.intro;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.intro,
        builder: (context, state) => const IntroScreen(),
      ),
      GoRoute(
        path: AppRoutes.journey,
        builder: (context, state) => const JourneyScreen(),
      ),
      GoRoute(
        path: AppRoutes.shop,
        builder: (context, state) => const ShopScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.goalSetup,
        builder: (context, state) => const GoalSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.achievements,
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: AppRoutes.streak,
        builder: (context, state) => const StreakScreen(),
      ),
      GoRoute(
        path: AppRoutes.attributions,
        builder: (context, state) => const AttributionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.avatarCustomization,
        builder: (context, state) => const AvatarCustomizationScreen(),
      ),
      GoRoute(
        path: AppRoutes.avatarSelection,
        builder: (context, state) => const AvatarSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.lesson,
        builder: (context, state) {
          final lessonId = state.pathParameters['id']!;
          return LessonLoaderScreen(lessonId: lessonId);
        },
      ),
      GoRoute(
        path: AppRoutes.debugContent,
        redirect: (context, state) {
          final progress = ref.read(progressProvider).value;
          final isDev = progress?.isDeveloperModeEnabled ?? false;
          if (!kDebugMode && !isDev) {
            return AppRoutes.journey;
          }
          return null;
        },
        builder: (context, state) => const ContentDebugScreen(),
      ),
      GoRoute(
        path: AppRoutes.debugCheckpoint,
        redirect: (context, state) {
          final progress = ref.read(progressProvider).value;
          final isDev = progress?.isDeveloperModeEnabled ?? false;
          if (!kDebugMode && !isDev) {
            return AppRoutes.journey;
          }
          return null;
        },
        builder: (context, state) => const CheckpointRecorderScreen(),
      ),
      GoRoute(
        path: AppRoutes.game,
        builder: (context, state) {
          final gameId = state.pathParameters['id']!;
          return GameLoaderScreen(gameId: gameId);
        },
      ),
    ],
  );
});
