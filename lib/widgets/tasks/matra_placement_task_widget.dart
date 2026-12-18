import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/task_config.dart';
import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';
import '../../models/task.dart';
import '../../providers/audio_providers.dart';
import '../common/task_check_button.dart';
import '../common/task_header.dart';
import '../common/task_speaker_button.dart';

/// Displays a Gurmukhi word broken into letter/syllable slots and a bank of
/// vowel signs (matras). The learner drags each matra onto the right letter
/// slot (or taps a matra then taps a slot) to build [targetWord].
class MatraPlacementTaskWidget extends ConsumerStatefulWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback? onIncorrect;

  const MatraPlacementTaskWidget({
    super.key,
    required this.task,
    required this.onComplete,
    this.onIncorrect,
  });

  @override
  ConsumerState<MatraPlacementTaskWidget> createState() =>
      _MatraPlacementTaskWidgetState();
}

class _MatraPlacementTaskWidgetState
    extends ConsumerState<MatraPlacementTaskWidget>
    with SingleTickerProviderStateMixin {
  late final List<String> _segments;
  late final List<_MatraTile> _bankTiles;
  late final Map<int, _MatraTile?> _placedMatras;
  _MatraTile? _selectedBankTile;
  bool? _lastCheckCorrect;
  Timer? _audioTimer;

  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );

  @override
  void initState() {
    super.initState();
    _segments = List<String>.from(widget.task.content['segments'] as List);
    final rawBank = List<String>.from(
      widget.task.content['matraBank'] as List,
    );
    _bankTiles = [
      for (int i = 0; i < rawBank.length; i++)
        _MatraTile(id: i, matra: rawBank[i]),
    ]..shuffle(Random());
    _placedMatras = {for (int i = 0; i < _segments.length; i++) i: null};

    final audioFile = widget.task.content['audioFile'] as String? ?? '';
    _audioTimer = Timer(TaskConfig.autoPlayDelay, () {
      if (mounted && audioFile.isNotEmpty) {
        ref.read(audioServiceProvider).speak(audioFile);
      }
    });
  }

  @override
  void dispose() {
    _audioTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  bool get _hasAnyPlaced => _placedMatras.values.any((t) => t != null);

  String get _builtWord {
    final buffer = StringBuffer();
    for (int i = 0; i < _segments.length; i++) {
      buffer.write(_segments[i]);
      final placed = _placedMatras[i];
      if (placed != null) {
        buffer.write(placed.matra);
      }
    }
    return buffer.toString();
  }

  void _placeMatra(int slotIndex, _MatraTile tile) {
    if (_lastCheckCorrect == true) return;
    setState(() {
      final previous = _placedMatras[slotIndex];
      if (previous != null) {
        _bankTiles.add(previous);
      }
      _bankTiles.remove(tile);
      _placedMatras[slotIndex] = tile;
      _selectedBankTile = null;
      _lastCheckCorrect = null;
    });
  }

  void _removeMatra(int slotIndex) {
    if (_lastCheckCorrect == true) return;
    final existing = _placedMatras[slotIndex];
    if (existing == null) return;
    setState(() {
      _placedMatras[slotIndex] = null;
      _bankTiles.add(existing);
      _lastCheckCorrect = null;
    });
  }

  void _onSlotTap(int slotIndex) {
    if (_lastCheckCorrect == true) return;
    if (_selectedBankTile != null) {
      _placeMatra(slotIndex, _selectedBankTile!);
    } else if (_placedMatras[slotIndex] != null) {
      _removeMatra(slotIndex);
    }
  }

  void _toggleBankTile(_MatraTile tile) {
    if (_lastCheckCorrect == true) return;
    setState(() {
      _selectedBankTile = _selectedBankTile == tile ? null : tile;
    });
  }

  void _check() {
    if (_lastCheckCorrect == true) return;
    final targetWord = widget.task.content['targetWord'] as String;
    final isCorrect = _builtWord == targetWord;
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
    final content = widget.task.content;
    final emoji = content['emoji'] as String? ?? '';
    final audioFile = content['audioFile'] as String? ?? '';
    final customPrompt = content['prompt'] as String?;
    final headerTitle = (customPrompt != null && customPrompt.trim().isNotEmpty)
        ? customPrompt
        : UIStrings.matraPlacementInstruction;

    return Padding(
      padding: AppInsets.taskPage,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TaskHeader(title: headerTitle),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (emoji.isNotEmpty) ...[
                        Text(
                          emoji,
                          style: const TextStyle(fontSize: AppFontSizes.gridTileEmoji),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      TaskSpeakerButton(audioId: audioFile),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Live assembled word + interactive letter drop slots
                  AnimatedBuilder(
                    animation: _shakeController,
                    builder: (context, child) {
                      final sineValue = sin(_shakeController.value * 4 * pi);
                      return Transform.translate(
                        offset: Offset(sineValue * 10, 0),
                        child: child,
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.lg,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        border: Border.all(
                          color: _lastCheckCorrect == null
                              ? AppColors.border
                              : (_lastCheckCorrect!
                                  ? AppColors.success
                                  : AppColors.error),
                          width: AppSizes.borderThick,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _builtWord,
                            style: TextStyle(
                              fontSize: AppFontSizes.title,
                              fontWeight: FontWeight.bold,
                              color: _lastCheckCorrect == null
                                  ? AppColors.neutralStrong
                                  : (_lastCheckCorrect!
                                      ? AppColors.successDark
                                      : AppColors.errorDark),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.ms,
                            runSpacing: AppSpacing.ms,
                            alignment: WrapAlignment.center,
                            children: [
                              for (int i = 0; i < _segments.length; i++)
                                _LetterDropSlot(
                                  baseSegment: _segments[i],
                                  placedMatra: _placedMatras[i]?.matra,
                                  isCorrect: _lastCheckCorrect,
                                  hasSelectedTile: _selectedBankTile != null,
                                  onAccept: (tile) => _placeMatra(i, tile),
                                  onTap: () => _onSlotTap(i),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),
                  Text(
                    UIStrings.matraPlacementHint,
                    style: TextStyle(
                      fontSize: AppFontSizes.md,
                      color: AppColors.neutralText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Matra bank
                  Wrap(
                    spacing: AppSpacing.ms,
                    runSpacing: AppSpacing.ms,
                    alignment: WrapAlignment.center,
                    children: _bankTiles
                        .map(
                          (tile) => _MatraBankChip(
                            tile: tile,
                            isSelected: _selectedBankTile == tile,
                            onTap: () => _toggleBankTile(tile),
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
          TaskCheckButton(onPressed: _hasAnyPlaced ? _check : null),
        ],
      ),
    );
  }
}

class _LetterDropSlot extends StatelessWidget {
  final String baseSegment;
  final String? placedMatra;
  final bool? isCorrect;
  final bool hasSelectedTile;
  final void Function(_MatraTile tile) onAccept;
  final VoidCallback onTap;

  const _LetterDropSlot({
    required this.baseSegment,
    required this.placedMatra,
    required this.isCorrect,
    required this.hasSelectedTile,
    required this.onAccept,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final combined = placedMatra != null ? '$baseSegment$placedMatra' : baseSegment;

    return DragTarget<_MatraTile>(
      onAcceptWithDetails: (details) => onAccept(details.data),
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        final hasPlaced = placedMatra != null;

        Color bgColor = Colors.white;
        Color borderColor = AppColors.border;
        if (isHovered) {
          bgColor = AppColors.infoContainer;
          borderColor = AppColors.infoDark;
        } else if (hasPlaced) {
          if (isCorrect == true) {
            bgColor = AppColors.successContainer;
            borderColor = AppColors.success;
          } else if (isCorrect == false) {
            bgColor = Colors.red.shade50;
            borderColor = AppColors.error;
          } else {
            bgColor = AppColors.infoContainer;
            borderColor = AppColors.infoDark;
          }
        } else if (hasSelectedTile) {
          borderColor = AppColors.info;
        }

        return GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            constraints: const BoxConstraints(minWidth: 68, minHeight: 76),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: borderColor,
                width: isHovered || hasPlaced ? 2.5 : 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  combined,
                  style: TextStyle(
                    fontSize: AppFontSizes.displayLg,
                    fontWeight: FontWeight.bold,
                    color: hasPlaced
                        ? AppColors.infoDark
                        : AppColors.neutralStrong,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  hasPlaced ? '$placedMatra ✕' : '+',
                  style: TextStyle(
                    fontSize: AppFontSizes.smPlus,
                    fontWeight: FontWeight.bold,
                    color: hasPlaced
                        ? AppColors.infoDark
                        : AppColors.neutralMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MatraBankChip extends StatelessWidget {
  final _MatraTile tile;
  final bool isSelected;
  final VoidCallback onTap;

  const _MatraBankChip({
    required this.tile,
    required this.isSelected,
    required this.onTap,
  });

  Widget _buildChip({bool isFeedback = false}) {
    return Card(
      elevation: isFeedback ? AppElevations.medium : AppElevations.low,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.ms),
      ),
      child: Container(
        constraints: const BoxConstraints(minWidth: 64, minHeight: 60),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.infoContainer : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.ms),
          border: Border.all(
            color: isSelected ? AppColors.infoDark : AppColors.border,
            width: isSelected ? 2.5 : 1.5,
          ),
        ),
        child: Center(
          widthFactor: 1.0,
          child: Text(
            tile.matra,
            style: const TextStyle(
              fontSize: AppFontSizes.displayLg,
              fontWeight: FontWeight.bold,
              color: AppColors.infoDark,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chip = _buildChip();
    return Draggable<_MatraTile>(
      data: tile,
      feedback: Material(
        color: Colors.transparent,
        child: _buildChip(isFeedback: true),
      ),
      childWhenDragging: Opacity(opacity: AppOpacity.subtle, child: chip),
      child: GestureDetector(
        onTap: onTap,
        child: chip,
      ),
    );
  }
}

class _MatraTile {
  final int id;
  final String matra;

  const _MatraTile({required this.id, required this.matra});
}
