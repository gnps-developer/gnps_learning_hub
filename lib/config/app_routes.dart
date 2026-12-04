import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Centralized route constants and path builders for type-safe navigation.
class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const intro = '/intro';
  static const journey = '/';
  static const shop = '/shop';
  static const profile = '/profile';
  static const goalSetup = '/goalsetup';
  static const achievements = '/achievements';
  static const streak = '/streak';
  static const attributions = '/attributions';
  static const avatarCustomization = '/avatarcustomization';
  static const avatarSelection = '/avatarselection';
  static const settings = '/settings';
  static const debugContent = '/debug/content';
  static const debugCheckpoint = '/debug/checkpoint';
  static const game = '/game/:id';
  static const lesson = '/lesson/:id';
  static const crosswordDebug = '/debug/crossword';

  /// Helper path builders
  static String gamePath(String gameId) => '/game/$gameId';
  static String lessonPath(String lessonId) => '/lesson/$lessonId';

  /// Route prefixes that are allowed to be accessed via deep links
  /// even if the user has not completed onboarding.
  static const List<String> anonymousDeepLinkPrefixes = [
    '/game/',
    '/lesson/',
  ];

  /// Checks if a given location matches an allowed anonymous deep link route.
  static bool isAllowedAnonymousDeepLink(String location) {
    return anonymousDeepLinkPrefixes.any((prefix) => location.startsWith(prefix));
  }
}

extension AppNavigationExtension on BuildContext {
  bool get canSafelyPop {
    try {
      final router = GoRouter.maybeOf(this);
      if (router != null) {
        return router.canPop();
      }
      return Navigator.canPop(this);
    } catch (_) {
      return Navigator.canPop(this);
    }
  }

  /// Checks if the current route was reached via standalone deep link
  /// (i.e. the Journey screen '/' is not in the navigation match history stack).
  bool get isStandaloneDeepLink {
    try {
      final router = GoRouter.maybeOf(this);
      if (router == null) return false;
      final matches = router.routerDelegate.currentConfiguration.matches;
      return !matches.any((m) => m.matchedLocation == AppRoutes.journey);
    } catch (_) {
      return false;
    }
  }

  /// Safely pops the current screen if a navigation history exists,
  /// or navigates to the Journey screen if opened directly via a deep link.
  void exitToJourney([Object? result]) {
    if (canSafelyPop) {
      try {
        pop(result);
      } catch (_) {
        go(AppRoutes.journey);
      }
    } else {
      try {
        go(AppRoutes.journey);
      } catch (_) {
        Navigator.of(this).pop(result);
      }
    }
  }
}
