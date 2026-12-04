import 'package:material_ui/material_ui.dart';
import '../../config/ui_config.dart';

/// A reusable tile component for 2x2 task grid options (e.g., matching pictures and letter selection).
class TaskGridTile extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool? isCorrect;
  final VoidCallback onTap;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;

  const TaskGridTile({
    super.key,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
    this.borderRadius = AppRadius.md,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    Color? borderColor;
    if (isSelected) {
      borderColor = (isCorrect ?? false) ? AppColors.success : AppColors.error;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          border: Border.all(
            color: borderColor ?? AppColors.border,
            width: AppSizes.borderThick,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: textStyle ??
                  const TextStyle(
                    fontSize: AppFontSizes.gridTileLetter,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
