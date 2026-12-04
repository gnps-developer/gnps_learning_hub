import 'package:material_ui/material_ui.dart';

import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';

class TaskClearButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const TaskClearButton({
    super.key,
    required this.onPressed,
    this.label = UIStrings.clearLabel,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.refresh, size: AppIconSizes.ml),
      label: Text(label),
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
    );
  }
}
