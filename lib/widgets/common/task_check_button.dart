import 'package:material_ui/material_ui.dart';

import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';

class TaskCheckButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const TaskCheckButton({
    super.key,
    required this.onPressed,
    this.label = UIStrings.checkLabel,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(140, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: const TextStyle(
          fontSize: AppFontSizes.lg,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
      child: Text(label),
    );
  }
}
