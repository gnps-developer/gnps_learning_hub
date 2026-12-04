import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/app_routes.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../models/journey.dart';
import '../providers/content_providers.dart';
import '../providers/progress_providers.dart';
import '../providers/shop_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Kick off content sync + progress loading in parallel.
    final journeyFuture = ref.read(journeySyncProvider.notifier).ready;
    final shopFuture = ref.read(shopCatalogProvider.future);
    await ref.read(progressProvider.notifier).registerAppOpen();

    final results = await Future.wait([journeyFuture, shopFuture]);
    final journey = results[0] as Journey;

    await ref
        .read(progressProvider.notifier)
        .ensureFirstLessonUnlocked(journey);

    // After "Ready!" is shown (via JourneyReady state), wait a brief moment before transitioning.
    await Future.delayed(AppDurations.medium);

    if (mounted) {
      final progress = ref.read(progressProvider).value;
      if (progress?.hasCompletedOnboarding ?? false) {
        context.go(AppRoutes.journey);
      } else {
        context.go(AppRoutes.intro);
      }
    }
  }

  String _statusText(JourneySyncState syncState) {
    return switch (syncState) {
      JourneyChecking() => UIStrings.checkingForUpdates,
      JourneyInstallingUpdate(:final toVersion) =>
        UIStrings.installingContent(toVersion),
      JourneyReady() => UIStrings.readyLabel,
    };
  }

  @override
  Widget build(BuildContext context) {
    final syncState = ref.watch(journeySyncProvider);
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  UIStrings.appNameCaps,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: onPrimary,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Image.asset(
                    'assets/logo/logo.jpg',
                    width: AppSizes.splashLogo,
                    height: AppSizes.splashLogo,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  UIStrings.appNameGurmukhi,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(color: onPrimary, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: AppSpacing.xxl),
                SizedBox(
                  width: AppSpacing.lg,
                  height: AppSpacing.lg,
                  child: CircularProgressIndicator(
                    color: onPrimary,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _statusText(syncState),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: onPrimary.withValues(alpha: AppOpacity.emphasized),
                      ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  UIStrings.byGNPS,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: onPrimary.withValues(alpha: AppOpacity.emphasized),
                        letterSpacing: 5,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
