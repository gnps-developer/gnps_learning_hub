import 'package:material_ui/material_ui.dart';

import '../../config/ui_config.dart';

class TaskResultPreview extends StatelessWidget {
  final String text;
  final bool? isCorrect;
  final double fontSize;

  const TaskResultPreview({
    super.key,
    required this.text,
    this.isCorrect,
    this.fontSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.ms),
      decoration: BoxDecoration(
        color: AppColors.infoContainer.withValues(alpha: AppOpacity.medium),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: isCorrect == null
              ? Colors.black
              : (isCorrect! ? AppColors.success : AppColors.error),
        ),
      ),
    );
  }
}
