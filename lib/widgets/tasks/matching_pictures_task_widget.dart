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
import '../common/task_grid_tile.dart';

class MatchingPicturesTaskWidget extends ConsumerStatefulWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback? onIncorrect;

  const MatchingPicturesTaskWidget({
    super.key,
    required this.task,
    required this.onComplete,
    this.onIncorrect,
  });

  @override
  ConsumerState<MatchingPicturesTaskWidget> createState() =>
      _MatchingPicturesTaskWidgetState();
}

class _MatchingPicturesTaskWidgetState
    extends ConsumerState<MatchingPicturesTaskWidget>
    with SingleTickerProviderStateMixin {
  late final List<String> _options;
  String? _selected;
  bool? _isCorrect;

  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );

  @override
  void initState() {
    super.initState();
    final correct = widget.task.content['correctEmoji'] as String;
    final distractors = List<String>.from(
      widget.task.content['distractorEmojis'] as List,
    );
    _options = [correct, ...distractors]..shuffle(Random());

    // Auto-play the target word sound after a short delay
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

    final correct = widget.task.content['correctEmoji'] as String;
    setState(() {
      _selected = option;
      _isCorrect = option == correct;
    });

    if (option == correct) {
      Future.delayed(AppDurations.mediumSlow, widget.onComplete);
    } else {
      _shakeController.forward(from: 0.0);
      widget.onIncorrect?.call();
    }
  }

  Widget _buildTile(String emoji) {
    return TaskGridTile(
      text: emoji,
      isSelected: _selected == emoji,
      isCorrect: _isCorrect,
      onTap: () => _select(emoji),
      borderRadius: AppRadius.ms,
      textStyle: const TextStyle(fontSize: AppFontSizes.gridTileEmoji),
    );
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.task.content['word'] as String;
    const spacing = AppSpacing.ms;

    return Padding(
      padding: AppInsets.taskPage,
      child: Column(
        children: [
          const TaskHeader(
            title: UIStrings.matchingPicturesInstruction,
          ),
          const SizedBox(height: AppSpacing.xs),
          Column(
            children: [
              TaskSpeakerButton(
                audioId: widget.task.content['audioFile'] as String? ?? '',
              ),
              const SizedBox(height: AppSpacing.ms),
              Text(word, style: Theme.of(context).textTheme.displaySmall),
            ],
          ),
          const SizedBox(height: AppSpacing.ms),
          Expanded(
            child: AnimatedBuilder(
              animation: _shakeController,
              builder: (context, child) {
                final sineValue = sin(_shakeController.value * 4 * pi);
                return Transform.translate(
                  offset: Offset(sineValue * 8, 0),
                  child: child,
                );
              },
              child: Column(
                children: List.generate((_options.length / 2).ceil(), (rowIndex) {
                  final start = rowIndex * 2;
                  final end = min(start + 2, _options.length);
                  final rowItems = _options.sublist(start, end);

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: rowIndex > 0 ? spacing : 0.0),
                      child: Row(
                        children: [
                          for (int i = 0; i < rowItems.length; i++) ...[
                            if (i > 0) const SizedBox(width: spacing),
                            Expanded(child: _buildTile(rowItems[i])),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
