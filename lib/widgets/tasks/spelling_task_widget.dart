import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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

/// Presents an emoji + word bank; the child drags letter/syllable tiles
/// from the bank into a build area to spell the target word.
class SpellingTaskWidget extends ConsumerStatefulWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback? onIncorrect;

  const SpellingTaskWidget({
    super.key,
    required this.task,
    required this.onComplete,
    this.onIncorrect,
  });

  @override
  ConsumerState<SpellingTaskWidget> createState() => _SpellingTaskWidgetState();
}

class _SpellingTaskWidgetState extends ConsumerState<SpellingTaskWidget>
    with SingleTickerProviderStateMixin {
  late List<_Tile> _bankTiles;
  final List<_Tile> _builtTiles = [];
  bool? _lastCheckCorrect;

  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );

  @override
  void initState() {
    super.initState();
    final letterBank = List<String>.from(
      widget.task.content['letterBank'] as List,
    );
    _bankTiles = [
      for (int i = 0; i < letterBank.length; i++)
        _Tile(id: i, text: letterBank[i]),
    ]..shuffle(Random());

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

  void _moveToBuilt(_Tile tile) {
    setState(() {
      _bankTiles.remove(tile);
      _builtTiles.add(tile);
      _lastCheckCorrect = null;
    });
  }

  void _moveToBank(_Tile tile) {
    setState(() {
      _builtTiles.remove(tile);
      _bankTiles.add(tile);
      _lastCheckCorrect = null;
    });
  }

  void _check() {
    final targetWord = widget.task.content['targetWord'] as String;
    final built = _builtTiles.map((t) => t.text).join();
    final isCorrect = built == targetWord;
    setState(() => _lastCheckCorrect = isCorrect);

    if (isCorrect) {
      Future.delayed(AppDurations.mediumSlow, widget.onComplete);
    } else {
      HapticFeedback.heavyImpact();
      _shakeController.forward(from: 0.0);
      widget.onIncorrect?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final emoji = widget.task.content['emoji'] as String;
    final audioFile = widget.task.content['audioFile'] as String? ?? '';

    return Padding(
      padding: AppInsets.taskPage,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const TaskHeader(title: UIStrings.spellingInstruction),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    height: AppSizes.emojiBox,
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: AppFontSizes.hero)),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TaskSpeakerButton(audioId: audioFile),
                  const SizedBox(height: AppSpacing.md),

                  // Integrated Build Area + Preview
                  TaskInteractiveBuildArea<_Tile>(
                    onAccept: _moveToBuilt,
                    isCorrect: _lastCheckCorrect,
                    shakeController: _shakeController,
                    hintText: UIStrings.dragLettersHere,
                    children: [
                      if (_builtTiles.isNotEmpty)
                        TaskBuiltTile(
                          text: _builtTiles.map((t) => t.text).join(),
                          fontSize: AppFontSizes.title,
                          onTap: () => _moveToBank(_builtTiles.last),
                          color: _lastCheckCorrect == null
                              ? null
                              : (_lastCheckCorrect!
                                    ? AppColors.success
                                    : AppColors.error),
                        ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Letter bank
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

class _Tile {
  final int id;
  final String text;

  _Tile({required this.id, required this.text});
}
