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
}
