import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';
import '../../providers/audio_providers.dart';

class TaskSpeakerButton extends ConsumerWidget {
  final String audioId;
  final double iconSize;

  const TaskSpeakerButton({
    super.key,
    required this.audioId,
    this.iconSize = 48,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        border: Border.all(
          color: colorScheme.primary,
          width: AppSizes.borderSemi,
        ),
        borderRadius: BorderRadius.circular(AppRadius.ms),
      ),
      child: IconButton(
        icon: Icon(Icons.campaign, size: iconSize),
        onPressed: () => ref.read(audioServiceProvider).speak(audioId),
        tooltip: UIStrings.hearPronunciation,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }
}
