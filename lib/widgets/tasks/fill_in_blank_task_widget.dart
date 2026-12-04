import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/task.dart';
import '../../providers/audio_providers.dart';
import '../../config/task_config.dart';
import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';
import '../common/task_speaker_button.dart';
import '../common/task_header.dart';
import '../common/task_letter_bank.dart';
import '../common/task_built_tile.dart';
import '../common/task_interactive_build_area.dart';

class FillInBlankTaskWidget extends ConsumerStatefulWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback? onIncorrect;

  const FillInBlankTaskWidget({
    super.key,
    required this.task,
    required this.onComplete,
    this.onIncorrect,
  });

  @override
  ConsumerState<FillInBlankTaskWidget> createState() =>
      _FillInBlankTaskWidgetState();
}

class _FillInBlankTaskWidgetState extends ConsumerState<FillInBlankTaskWidget>
    with SingleTickerProviderStateMixin {
  late final List<String> _shuffledOptions;
  String? _selected;
  bool? _isCorrect;

  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );

  @override
  void initState() {
    super.initState();
    _shuffledOptions =
        List<String>.from(widget.task.content['options'] as List)
          ..shuffle(Random());

    // Auto-play the sentence sound after a short delay
    final audioFile = widget.task.content['audioFile'] as String? ?? '';

    Future.delayed(TaskConfig.autoPlayDelay, () {
      if (mounted) {
        ref.read(audioServiceProvider).speak(audioFile);
      }
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _select(String option) {
    if (_isCorrect == true) return; // already completed, ignore further taps

    final correctWord = widget.task.content['correctWord'] as String;
    setState(() {
      _selected = option;
      _isCorrect = option == correctWord;
    });
    if (option == correctWord) {
      Future.delayed(AppDurations.mediumSlow, widget.onComplete);
    } else {
      _shakeController.forward(from: 0.0);
      widget.onIncorrect?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final parts = List<String>.from(
      widget.task.content['sentenceParts'] as List,
    );

    return Padding(
      padding: AppInsets.taskPage,
      child: Column(
        children: [
          const TaskHeader(title: UIStrings.fillInBlankInstruction),
          const SizedBox(height: AppSpacing.ms),
          TaskSpeakerButton(
            audioId: widget.task.content['audioFile'] as String? ?? '',
          ),
          const SizedBox(height: AppSpacing.ms),

          TaskInteractiveBuildArea<String>(
            onAccept: _select,
            isCorrect: _isCorrect,
            shakeController: _shakeController,
            hintText: '',
            children: parts.map((p) {
              final isBlank = p == UIStrings.blankPlaceholder;
              Color? tileColor;
              if (isBlank) {
                tileColor = _isCorrect == null
                    ? AppColors.infoDark
                    : (_isCorrect! ? AppColors.success : AppColors.error);
              } else {
                tileColor = Colors.black87;
              }

              return TaskBuiltTile(
                text: isBlank
                    ? (_selected ?? UIStrings.blankPlaceholder)
                    : p,
                onTap: () {
                  if (isBlank && _isCorrect != true) {
                    setState(() => _selected = null);
                  }
                },
                color: tileColor,
                fontSize: AppFontSizes.title,
              );
            }).toList(),
          ),

          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: _shuffledOptions.map((option) {
              return TaskLetterBank(text: option, onTap: () => _select(option));
            }).toList(),
          ),
        ],
      ),
    );
  }
}
