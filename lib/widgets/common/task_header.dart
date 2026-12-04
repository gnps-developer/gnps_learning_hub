import 'package:material_ui/material_ui.dart';

import '../../config/ui_config.dart';

class TaskHeader extends StatelessWidget {
  final String title;

  const TaskHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.neutralStrong,
          ),
      textAlign: TextAlign.center,
    );
  }
}
