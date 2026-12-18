import 'package:material_ui/material_ui.dart';

import '../../config/reward_config.dart';
import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';

class CurrentLessonBanner extends StatelessWidget {
  final String lessonTitle;
  final String? sectionTitle;
  final int taskIndex;
  final int totalTasks;
  final int streak;
  final int points;
  final VoidCallback onBack;
  final VoidCallback? onTapHint;
  final GlobalKey? iconKey;

  const CurrentLessonBanner({
    super.key,
    required this.lessonTitle,
    this.sectionTitle,
    required this.taskIndex,
    required this.totalTasks,
    required this.streak,
    required this.points,
    required this.onBack,
    this.onTapHint,
    this.iconKey,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progressFraction = totalTasks == 0 ? 0.0 : (taskIndex) / totalTasks;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(AppSpacing.ms, AppSpacing.sm, AppSpacing.ml, AppSpacing.ml),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xxl),
          bottomRight: Radius.circular(AppRadius.xxl),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: scheme.onPrimary),
                onPressed: onBack,
              ),
              const Spacer(),
              if (onTapHint != null) ...[
                IconButton(
                  icon: Icon(Icons.lightbulb_outline, color: scheme.onPrimary),
                  tooltip: UIStrings.hintLabel,
                  onPressed: onTapHint,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              _StatChip(
                icon: Icons.local_fire_department,
                color: AppColors.streakAccent,
                value: '$streak',
              ),
              const SizedBox(width: AppSpacing.sm),
              _PointsChip(chipKey: iconKey, value: points),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lessonTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (sectionTitle != null)
                  Text(
                    sectionTitle!,
                    style: TextStyle(
                      color: scheme.onPrimary.withValues(alpha: AppOpacity.high),
                      fontSize: AppFontSizes.md,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.ms),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: LinearProgressIndicator(
                    value: progressFraction,
                    minHeight: AppSizes.progressThin,
                    backgroundColor: scheme.onPrimary.withValues(alpha: AppOpacity.quarter),
                    valueColor: AlwaysStoppedAnimation(scheme.onPrimary),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${UIStrings.taskLabel} ${taskIndex + 1} ${UIStrings.ofLabel} $totalTasks',
                  style: TextStyle(
                    color: scheme.onPrimary.withValues(alpha: AppOpacity.high),
                    fontSize: AppFontSizes.smPlus,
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

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ms, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: AppOpacity.faintPlus),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: AppIconSizes.md),
          const SizedBox(width: AppSpacing.xs),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// The points/reward chip. Split out from _StatChip because it needs an
/// attachable [chipKey] (the burst animation's landing target) and a
/// smooth count-up when [value] changes rather than jumping straight to
/// the new number — TweenAnimationBuilder animates from whatever's
/// currently on screen to the new end value automatically.
class _PointsChip extends StatelessWidget {
  final GlobalKey? chipKey;
  final int value;

  const _PointsChip({this.chipKey, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: chipKey,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ms, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: AppOpacity.faintPlus),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(RewardConfig.icon, color: RewardConfig.color, size: AppIconSizes.md),
          const SizedBox(width: AppSpacing.xs),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value.toDouble()),
            duration: AppDurations.slowPlus,
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, child) => Text(
              '${animatedValue.round()}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
