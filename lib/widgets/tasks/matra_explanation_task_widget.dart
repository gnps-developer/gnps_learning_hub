import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/task.dart';
import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';
import '../common/task_speaker_button.dart';
import '../common/task_header.dart';
import '../common/task_done_button.dart';

class MatraExplanationTaskWidget extends ConsumerStatefulWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback? onIncorrect;
  final bool isHintMode;

  const MatraExplanationTaskWidget({
    super.key,
    required this.task,
    required this.onComplete,
    this.onIncorrect,
    this.isHintMode = false,
  });

  @override
  ConsumerState<MatraExplanationTaskWidget> createState() =>
      _MatraExplanationTaskWidgetState();
}

class _MatraExplanationTaskWidgetState
    extends ConsumerState<MatraExplanationTaskWidget> {
  @override
  void initState() {
    super.initState();
    // No sound for the matra itself; sound plays only when tapping example speakers.
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.task.content;
    final matra = content['matra'] as String? ?? '';
    final displayMatra = content['displayMatra'] as String? ?? matra;
    final name = content['name'] as String? ?? '';
    final description = content['description'] as String? ?? '';
    final examples = (content['examples'] as List?) ?? [];

    return Padding(
      padding: AppInsets.taskPage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TaskHeader(title: name),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.infoContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Text(
                displayMatra,
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: AppColors.infoDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            description,
            style: const TextStyle(
              fontSize: AppFontSizes.lg,
              color: AppColors.neutralText,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Example in Words:',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.neutralStrong,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...examples.map((exRaw) {
                    final ex = Map<String, dynamic>.from(exRaw as Map);
                    final consonant = ex['consonant'] as String? ?? '';
                    final syllable = ex['syllable'] as String? ?? '';
                    final word = ex['word'] as String? ?? '';
                    final transliteration = ex['transliteration'] as String? ?? '';
                    final meaning = ex['meaning'] as String? ?? '';
                    final emoji = ex['emoji'] as String? ?? '📖';
                    final exAudio = ex['audioFile'] as String? ?? '';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              side: const BorderSide(color: AppColors.border, width: 2),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Row(
                                children: [
                                  Text(
                                    emoji,
                                    style: const TextStyle(fontSize: 64),
                                  ),
                                  const SizedBox(width: AppSpacing.lg),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Row(
                                            children: [
                                              Text(
                                                '$consonant + $matra = $syllable',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 22,
                                                  color: AppColors.infoDark,
                                                ),
                                              ),
                                              const SizedBox(width: 14),
                                              Text(
                                                '→ $word',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 30,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '$transliteration ($meaning)',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            color: AppColors.neutralText,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (exAudio.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Center(
                              child: TaskSpeakerButton(
                                audioId: exAudio,
                                iconSize: 48,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TaskDoneButton(
            onPressed: widget.onComplete,
            label: widget.isHintMode ? UIStrings.gotItLabel : UIStrings.nextLabel,
          ),
        ],
      ),
    );
  }
}
