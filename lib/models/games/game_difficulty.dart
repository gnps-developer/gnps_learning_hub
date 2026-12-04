import 'package:material_ui/material_ui.dart';
import '../../config/ui_strings.dart';

enum GameDifficulty {
  easy,
  medium,
  hard;

  String get displayName {
    switch (this) {
      case GameDifficulty.easy:
        return UIStrings.easy;
      case GameDifficulty.medium:
        return UIStrings.medium;
      case GameDifficulty.hard:
        return UIStrings.hard;
    }
  }

  IconData get icon {
    switch (this) {
      case GameDifficulty.easy:
        return Icons.child_care;
      case GameDifficulty.medium:
        return Icons.directions_run;
      case GameDifficulty.hard:
        return Icons.fireplace;
    }
  }
}
