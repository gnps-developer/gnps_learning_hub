import 'package:material_ui/material_ui.dart';

/// Centralized design system constants for colors, spacing, radius, font sizes, and durations.
class AppColors {
  AppColors._();

  // Semantic Status Colors
  static const MaterialColor success = Colors.green;
  static const MaterialColor error = Colors.red;
  static const MaterialColor warning = Colors.orange;
  static const MaterialColor info = Colors.blue;
  static const heart = Colors.red;
  static const streak = Colors.orange;

  // Status Shades (explicit so callers don't depend on MaterialColor shades)
  static const successDark = Color(0xFF388E3C); // green.shade700
  static const successDarker = Color(0xFF1B5E20); // green.shade900
  static const successContainer = Color(0xFFC8E6C9); // green.shade100
  static const errorDark = Color(0xFFD32F2F); // red.shade700
  static const warningDark = Color(0xFFF57C00); // orange.shade700
  static const warningDarker = Color(0xFFEF6C00); // orange.shade800
  static const infoDark = Color(0xFF1976D2); // blue.shade700
  static const infoContainer = Color(0xFFE3F2FD); // blue.shade50

  // Neutrals
  static const neutral = Color(0xFF9E9E9E); // grey
  static const neutralBg = Color(0xFFEEEEEE); // grey.shade200
  static const border = Color(0xFFE0E0E0); // grey.shade300
  static const neutralMuted = Color(0xFFBDBDBD); // grey.shade400
  static const neutralText = Color(0xFF757575); // grey.shade600
  static const neutralStrong = Color(0xFF37474F); // blueGrey.shade800
  static const surfaceMuted = Color(0xFFFAFAFA); // grey.shade50

  // Accents
  static const streakAccent = Colors.orangeAccent;

  // Trophy Colors
  static const bronze = Color(0xFFCD7F32);
  static const silver = Color(0xFFC0C0C0);
  static const gold = Color(0xFFFFD700);
  static const master = Color(0xFFA020F0); // Deep Purple for Master achievement

  // Theme
  static const defaultSeedArgb = 0xFF2196F3;
  static const defaultSeed = Color(defaultSeedArgb);
  static const themeSeeds = <Color>[
    Colors.blue,
    Colors.purple,
    Colors.pink,
    Colors.red,
    Colors.orange,
    Colors.amber,
    Colors.green,
    Colors.teal,
    Colors.indigo,
  ];

  /// Random bubble colours used by the Bubble Pop game.
  static const bubblePalette = <Color>[
    Colors.red,
    Colors.orange,
    Colors.amber,
    Colors.green,
    Colors.teal,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.pink,
  ];

  /// Confetti colours.
  static const confettiPalette = <Color>[
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.pink,
  ];

  // Backgrounds & Overlays
  static final overlayDark = Colors.black.withValues(alpha: 0.85);
  static final barrierDark = Colors.black.withValues(alpha: 0.5);
  static final scrim = Colors.black.withValues(alpha: 0.5);

  // Shadows (using standard Material values)
  static final shadowLight = Colors.black.withValues(alpha: 0.1);
  static final shadowMedium = Colors.black.withValues(alpha: 0.3);
  static final shadowDark = Colors.black.withValues(alpha: 0.5);
}

/// Canonical 4-pt spacing scale (2 is reserved for hairlines).
class AppSpacing {
  AppSpacing._();

  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const ms = 12.0;
  static const md = 16.0;
  static const ml = 20.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

/// Reusable padding combinations built from [AppSpacing].
class AppInsets {
  AppInsets._();

  static const screen = EdgeInsets.all(AppSpacing.lg);
  static const card = EdgeInsets.all(AppSpacing.md);
  static const taskPage = EdgeInsets.fromLTRB(
    AppSpacing.ms,
    AppSpacing.md,
    AppSpacing.ms,
    AppSpacing.lg,
  );
  static const button = EdgeInsets.symmetric(vertical: AppSpacing.md);
  static const chip = EdgeInsets.symmetric(
    horizontal: AppSpacing.ms,
    vertical: AppSpacing.sm,
  );
  static const chipTight = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: AppSpacing.xs,
  );
  static const listRow = EdgeInsets.symmetric(
    horizontal: AppSpacing.ml,
    vertical: AppSpacing.ms,
  );
  static const listRowDense = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.ms,
  );
}

class AppRadius {
  AppRadius._();

  static const xs = 4.0;
  static const sm = 8.0;
  static const ms = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 28.0;
  static const pill = 40.0;
}

class AppFontSizes {
  AppFontSizes._();

  static const xs = 9.0;
  static const xxs = 10.0;
  static const sm = 11.0;
  static const smPlus = 12.0;
  static const ms = 13.0;
  static const md = 14.0;
  static const ml = 16.0;
  static const lg = 18.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxlPlus = 26.0;
  static const display = 28.0;
  static const displayLg = 32.0;
  static const title = 36.0;
  static const headline = 40.0;
  static const headlineLg = 42.0;
  static const gridTileLetter = 48.0;
  static const gridTileEmoji = 64.0;
  static const hero = 96.0;
}

class AppDurations {
  AppDurations._();

  static const tick = Duration(milliseconds: 16);
  static const fast = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 400);
  static const mediumPlus = Duration(milliseconds: 500);
  static const mediumSlow = Duration(milliseconds: 600);
  static const slow = Duration(milliseconds: 800);
  static const slowPlus = Duration(milliseconds: 900);
  static const settle = Duration(milliseconds: 1000);
  static const transition = Duration(milliseconds: 1200);
  static const hop = Duration(milliseconds: 1400);
  static const celebration = Duration(milliseconds: 1500);
  static const burst = Duration(milliseconds: 1700);
  static const startup = Duration(milliseconds: 2400);
  static const short = Duration(seconds: 2);
  static const long = Duration(seconds: 3);
  static const ambient = Duration(seconds: 8);
  static const ambientSlow = Duration(seconds: 9);
  static const overlayLong = Duration(seconds: 10);
}

/// Named alpha steps for `Color.withValues(alpha: ...)`.
class AppOpacity {
  AppOpacity._();

  static const ghost = 0.05;
  static const faint = 0.1;
  static const faintPlus = 0.15;
  static const subtle = 0.2;
  static const quarter = 0.25;
  static const disabled = 0.3;
  static const thirtyFive = 0.35;
  static const muted = 0.4;
  static const medium = 0.5;
  static const fiftyFive = 0.55;
  static const strong = 0.6;
  static const emphasized = 0.7;
  static const threeQuarter = 0.75;
  static const high = 0.8;
  static const overlay = 0.85;
  static const solid = 0.9;
  static const almostOpaque = 0.95;
  static const zero = 0.0;
}

class AppIconSizes {
  AppIconSizes._();

  static const xs = 11.0;
  static const sm = 16.0;
  static const smPlus = 18.0;
  static const md = 20.0;
  static const mdPlus = 22.0;
  static const ml = 24.0;
  static const mlPlus = 26.0;
  static const lg = 28.0;
  static const lgPlus = 30.0;
  static const xl = 32.0;
  static const xxl = 40.0;
  static const hero = 48.0;
  static const display = 64.0;
  static const giant = 72.0;
  static const massive = 110.0;
  static const colossal = 120.0;
  static const avatar = 300.0;
}

class AppSizes {
  AppSizes._();

  static const buttonMin = Size(140, 56);
  static const buildAreaMinHeight = 110.0;
  static const chipBarHeight = 44.0;
  static const splashLogo = 240.0;
  static const progressThin = 8.0;
  static const borderHairline = 0.5;
  static const borderThin = 1.0;
  static const borderSemi = 1.5;
  static const borderMedium = 2.0;
  static const borderThick = 3.0;
  static const borderHeavy = 4.0;
  static const borderExtraHeavy = 6.0;
  static const boardMax = 400.0;
  static const avatarLarge = 96.0;
  static const avatarPreviewMaxWidth = 300.0;
  static const avatarPreviewMaxHeight = 375.0;
  static const swatch = 40.0;
  static const bannerIcon = 36.0;
  static const dialSize = 90.0;
  static const gameNode = 60.0;
  static const celebrationCard = 320.0;
  static const celebrationCardHeight = 350.0;
  static const celebrationAvatar = 220.0;
  static const buttonSmallHeight = 30.0;
  static const emojiBox = 140.0;
}

class AppElevations {
  AppElevations._();

  static const none = 0.0;
  static const low = 2.0;
  static const medium = 4.0;
}
