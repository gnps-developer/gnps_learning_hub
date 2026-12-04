import 'package:material_ui/material_ui.dart';

import '../../config/ui_config.dart';

class TaskLetterBank extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Widget? feedback;
  final Object? data;

  const TaskLetterBank({
    super.key,
    required this.text,
    required this.onTap,
    this.feedback,
    this.data,
  });

  @override
  Widget build(BuildContext context) {
    final chip = Card(
      elevation: AppElevations.low,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.ms)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ml, vertical: AppSpacing.ms),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.ms),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: AppFontSizes.xxlPlus, fontWeight: FontWeight.bold),
        ),
      ),
    );

    if (data != null) {
      return Draggable(
        data: data,
        feedback: feedback ?? Material(color: Colors.transparent, child: chip),
        childWhenDragging: Opacity(opacity: 0.2, child: chip),
        child: GestureDetector(
          onTap: onTap,
          child: chip,
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: chip,
    );
  }
}
