import 'package:material_ui/material_ui.dart';
import '../../config/reward_config.dart';
import '../../config/ui_config.dart';

class GemBalance extends StatelessWidget {
  final int points;

  const GemBalance({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.ms),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(RewardConfig.icon, color: RewardConfig.color, size: AppIconSizes.lg),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$points',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            RewardConfig.labelPlural,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.neutralText),
          ),
        ],
      ),
    );
  }
}
