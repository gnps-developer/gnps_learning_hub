import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/task.dart';
import '../../providers/audio_providers.dart';
import '../../config/task_config.dart';
import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';
import '../common/task_speaker_button.dart';
import '../common/task_check_button.dart';
import '../common/task_header.dart';
import '../common/task_letter_bank.dart';
import '../common/task_built_tile.dart';
import '../common/task_interactive_build_area.dart';

class ArrangeSentenceTaskWidget extends ConsumerStatefulWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback? onIncorrect;

  const ArrangeSentenceTaskWidget({
    super.key,
    required this.task,
    required this.onComplete,
    this.onIncorrect,
  });

  @override
  ConsumerState<ArrangeSentenceTaskWidget> createState() =>
      _ArrangeSentenceTaskWidgetState();
}

class _ArrangeSentenceTaskWidgetState
    extends ConsumerState<ArrangeSentenceTaskWidget>
    with SingleTickerProviderStateMixin {
  late List<_WordTile> _bankTiles;
  final List<_WordTile> _builtTiles = [];
  bool? _lastCheckCorrect;

  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );

  @override
  void initState() {
    super.initState();
    final words = List<String>.from(widget.task.content['words'] as List);
    _bankTiles = [
      for (int i = 0; i < words.length; i++)
        _WordTile(originalIndex: i, text: words[i]),
    ]..shuffle(Random());

    // Auto-play the full sentence sound after a short delay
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

  void _moveToBuilt(_WordTile tile) {
    setState(() {
      _bankTiles.remove(tile);
      _builtTiles.add(tile);
      _lastCheckCorrect = null;
    });
  }

  void _moveToBank(_WordTile tile) {
    setState(() {
      _builtTiles.remove(tile);
      _bankTiles.add(tile);
      _lastCheckCorrect = null;
    });
  }

  void _check() {
    final correctOrder = List<int>.from(
      widget.task.content['correctOrder'] as List,
    );
    final builtOrder = _builtTiles.map((t) => t.originalIndex).toList();
    final isCorrect =
        builtOrder.length == correctOrder.length &&
        List.generate(
          builtOrder.length,
          (i) => builtOrder[i] == correctOrder[i],
        ).every((b) => b);

    setState(() => _lastCheckCorrect = isCorrect);
    if (isCorrect) {
      Future.delayed(AppDurations.mediumSlow, widget.onComplete);
    } else {
      _shakeController.forward(from: 0.0);
      widget.onIncorrect?.call();
    }
  }

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: AppInsets.taskPage,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const TaskHeader(
                    title: UIStrings.arrangeSentenceInstruction,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TaskSpeakerButton(
                    audioId: widget.task.content['audioFile'] as String? ?? '',
                  ),
                  const SizedBox(height: AppSpacing.ms),

                  TaskInteractiveBuildArea<_WordTile>(
                    onAccept: _moveToBuilt,
                    isCorrect: _lastCheckCorrect,
                    shakeController: _shakeController,
                    hintText: UIStrings.dragWordsHere,
                    children: _builtTiles
                        .map(
                          (t) => TaskBuiltTile(
                            text: t.text,
                            fontSize: AppFontSizes.title,
                            onTap: () => _moveToBank(t),
                            color: _lastCheckCorrect == null
                                ? AppColors.infoDark
                                : (_lastCheckCorrect!
                                      ? AppColors.success
                                      : AppColors.error),
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: AppSpacing.ms),

                  // Word bank
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: _bankTiles
                        .map(
                          (t) => TaskLetterBank(
                            text: t.text,
                            data: t,
                            onTap: () => _moveToBuilt(t),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TaskCheckButton(onPressed: _builtTiles.isEmpty ? null : _check),
        ],
      ),
    );
  }
}

class _WordTile {
  final int originalIndex;
  final String text;

  _WordTile({required this.originalIndex, required this.text});
}
