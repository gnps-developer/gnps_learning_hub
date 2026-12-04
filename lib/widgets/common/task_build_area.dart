import 'dart:math';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';

class TaskBuildArea extends StatelessWidget {
  final List<Widget> children;
  final bool? isCorrect;
  final AnimationController? shakeController;
  final String hintText;
  final double spacing;

  const TaskBuildArea({
    super.key,
    required this.children,
    this.isCorrect,
    this.shakeController,
    this.hintText = UIStrings.dragItemsHere,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: AppSizes.buildAreaMinHeight),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ml, vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        border: Border.all(
          color: isCorrect == null
              ? AppColors.border
              : (isCorrect! ? AppColors.success : AppColors.error),
          width: AppSizes.borderThick,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Wrap(
        spacing: spacing,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children.isEmpty
            ? [
                Text(
                  hintText,
                  style: TextStyle(
                    color: AppColors.neutralMuted,
                    fontSize: AppFontSizes.lg,
                    fontWeight: FontWeight.w500,
                  ),
                )
              ]
            : children,
      ),
    );

    if (shakeController != null) {
      return AnimatedBuilder(
        animation: shakeController!,
        builder: (context, child) {
          final sineValue = sin(shakeController!.value * 4 * pi);
          return Transform.translate(
            offset: Offset(sineValue * 10, 0),
            child: child,
          );
        },
        child: content,
      );
    }

    return content;
  }
}
