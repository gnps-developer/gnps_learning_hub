import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:go_router/go_router.dart';

import 'package:gnps_learning_hub/main.dart';
import 'package:gnps_learning_hub/config/router.dart';
import 'package:gnps_learning_hub/providers/progress_providers.dart';
import 'package:gnps_learning_hub/providers/content_providers.dart';
import 'package:gnps_learning_hub/providers/shop_providers.dart';
import 'package:gnps_learning_hub/models/progress.dart';
import 'package:gnps_learning_hub/models/journey.dart';
import 'package:gnps_learning_hub/models/shop/shop_item.dart';

import 'package:gnps_learning_hub/screens/splash_screen.dart';
import 'package:gnps_learning_hub/screens/journey_screen.dart';
import 'package:gnps_learning_hub/screens/intro_screen.dart';
import 'package:gnps_learning_hub/screens/shop_screen.dart';
import 'package:gnps_learning_hub/screens/profile_screen.dart';
import 'package:gnps_learning_hub/screens/achievements_screen.dart';
import 'package:gnps_learning_hub/screens/streak_screen.dart';
import 'package:gnps_learning_hub/screens/attributions_screen.dart';
import 'package:gnps_learning_hub/screens/avatar_customization_screen.dart';
import 'package:gnps_learning_hub/screens/settings_screen.dart';
import 'package:gnps_learning_hub/screens/game_loader_screen.dart';
import 'package:gnps_learning_hub/screens/lesson_loader_screen.dart';
import 'package:gnps_learning_hub/tools/content_debug_screen.dart';
import 'package:gnps_learning_hub/tools/tracing_checkpoint_recorder_screen.dart';

import 'package:gnps_learning_hub/repositories/progress_repository.dart';
import 'package:gnps_learning_hub/services/progress_service.dart';
import 'package:gnps_learning_hub/services/audio_service.dart';

class MockJourneySyncNotifier extends StateNotifier<JourneySyncState>
    implements JourneySyncNotifier {
  MockJourneySyncNotifier()
      : super(const JourneyReady(
          journey: Journey(version: 1, lessons: [], games: []),
          wasUpdated: false,
        ));

  @override
  Future<Journey> get ready =>
      Future.value(const Journey(version: 1, lessons: [], games: []));
}

class MockProgressRepository extends ProgressRepository {
  final LocalProgress initialProgress;

  MockProgressRepository(this.initialProgress);

  @override
  Future<LocalProgress> load() async => initialProgress;

  @override
  Future<void> save(LocalProgress progress) async {}

  @override
  Future<void> clear() async {}
}

class MockProgressService extends ProgressService {
  MockProgressService(super.repository);

  @override
  Future<LocalProgress> registerAppOpen(LocalProgress progress) async => progress;

  @override
  Future<LocalProgress> ensureFirstLessonUnlocked(LocalProgress progress, Journey journey) async {
    return progress;
  }
}

class MockAudioService extends AudioService {}

ProgressNotifier mockProgressNotifier({
  bool isDeveloperModeEnabled = false,
  bool hasCompletedOnboarding = true,
}) {
  final p = LocalProgress(
    isDeveloperModeEnabled: isDeveloperModeEnabled,
    hasCompletedOnboarding: hasCompletedOnboarding,
  );
  final mockRepo = MockProgressRepository(p);
  return ProgressNotifier(
    mockRepo,
    MockProgressService(mockRepo),
    MockAudioService(),
  )..state = AsyncValue.data(p);
}

void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final tempDir = Directory.systemTemp.createTempSync('hive_routing_test');
  Hive.init(tempDir.path);
  await Hive.openBox('progress');

  List<Override> createOverrides({
    bool isDeveloperModeEnabled = false,
    bool hasCompletedOnboarding = true,
  }) {
    return [
      progressProvider.overrideWith((ref) => mockProgressNotifier(
            isDeveloperModeEnabled: isDeveloperModeEnabled,
            hasCompletedOnboarding: hasCompletedOnboarding,
          )),
      journeySyncProvider.overrideWith((ref) => MockJourneySyncNotifier()),
      shopCatalogProvider.overrideWith((ref) async => <ShopItem>[]),
    ];
  }

  Future<GoRouter> pumpApp(
    WidgetTester tester, {
    bool isDeveloperModeEnabled = false,
    bool hasCompletedOnboarding = true,
  }) async {
    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(
          isDeveloperModeEnabled: isDeveloperModeEnabled,
          hasCompletedOnboarding: hasCompletedOnboarding,
        ),
        child: Consumer(
          builder: (context, ref, child) {
            router = ref.watch(routerProvider);
            return const LearningHubApp();
          },
        ),
      ),
    );
    return router;
  }

  group('Routing Coverage Tests', () {
    testWidgets('Initial route is SplashScreen', (WidgetTester tester) async {
      await pumpApp(tester);
      expect(find.byType(SplashScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
    });

    testWidgets('Completed onboarding redirects from /intro to JourneyScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester, hasCompletedOnboarding: true);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.intro);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(JourneyScreen), findsOneWidget);
    });

    testWidgets('Incomplete onboarding redirects from /shop to IntroScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester, hasCompletedOnboarding: false);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(IntroScreen), findsOneWidget);

      router.go(AppRoutes.shop);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(IntroScreen), findsOneWidget);
    });

    testWidgets('Incomplete onboarding allows deep linking to game route without redirecting to IntroScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester, hasCompletedOnboarding: false);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.gamePath('bubble_pop_letters'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(GameLoaderScreen), findsOneWidget);
    });

    testWidgets('Route AppRoutes.journey resolves to JourneyScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.journey);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(JourneyScreen), findsOneWidget);
    });

    testWidgets('Route AppRoutes.shop resolves to ShopScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.shop);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ShopScreen), findsOneWidget);
    });

    testWidgets('Route AppRoutes.profile resolves to ProfileScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.profile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('Route AppRoutes.achievements resolves to AchievementsScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.achievements);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AchievementsScreen), findsOneWidget);
    });

    testWidgets('Route AppRoutes.streak resolves to StreakScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.streak);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(StreakScreen), findsOneWidget);
    });

    testWidgets('Route AppRoutes.attributions resolves to AttributionsScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.attributions);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AttributionsScreen), findsOneWidget);
    });

    testWidgets('Route AppRoutes.avatarCustomization resolves to AvatarCustomizationScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.avatarCustomization);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AvatarCustomizationScreen), findsOneWidget);
    });

    testWidgets('Route AppRoutes.settings resolves to SettingsScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.settings);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('Verify dynamic lesson route with parameter', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      final testId = "test_lesson_42";
      final path = AppRoutes.lessonPath(testId);
      expect(path, equals('/lesson/test_lesson_42'));

      router.go(path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(LessonLoaderScreen), findsOneWidget);
      final loaderWidget = tester.widget<LessonLoaderScreen>(find.byType(LessonLoaderScreen));
      expect(loaderWidget.lessonId, equals(testId));
    });

    testWidgets('Verify dynamic game route with parameter', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      final testId = "test_game_99";
      final path = AppRoutes.gamePath(testId);
      expect(path, equals('/game/test_game_99'));

      router.go(path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(GameLoaderScreen), findsOneWidget);
      final gameWidget = tester.widget<GameLoaderScreen>(find.byType(GameLoaderScreen));
      expect(gameWidget.gameId, equals(testId));
    });

    testWidgets('Debug Content route resolves to ContentDebugScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester, isDeveloperModeEnabled: true);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.debugContent);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ContentDebugScreen), findsOneWidget);
    });

    testWidgets('Debug Checkpoint route resolves to CheckpointRecorderScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester, isDeveloperModeEnabled: true);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.debugCheckpoint);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CheckpointRecorderScreen), findsOneWidget);
    });

    testWidgets('Invalid route falls back to JourneyScreen via errorBuilder', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go('/invalid/nonexistent/path');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(JourneyScreen), findsOneWidget);
    });

    testWidgets('Invalid lesson ID falls back to JourneyScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.lessonPath('nonexistent_lesson_id'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(JourneyScreen), findsOneWidget);
    });

    testWidgets('Invalid game ID falls back to JourneyScreen', (WidgetTester tester) async {
      final router = await pumpApp(tester);
      await tester.pump(const Duration(milliseconds: 500));
      router.go(AppRoutes.gamePath('nonexistent_game_id'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(JourneyScreen), findsOneWidget);
    });
  });
}
