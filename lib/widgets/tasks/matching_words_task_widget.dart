import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/task.dart';
import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';
import '../../providers/audio_providers.dart';
import '../common/task_header.dart';

class MatchingWordsTaskWidget extends ConsumerStatefulWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback? onIncorrect;

  const MatchingWordsTaskWidget({
    super.key,
    required this.task,
    required this.onComplete,
    this.onIncorrect,
  });

  @override
  ConsumerState<MatchingWordsTaskWidget> createState() =>
      _MatchingWordsTaskWidgetState();
}

class _MatchingWordsTaskWidgetState extends ConsumerState<MatchingWordsTaskWidget> {
  late final List<String> _gurmukhiWords;
  late final List<String> _englishWords;
  final Set<String> _completedGurmukhi = {};
  final Set<String> _completedEnglish = {};

  @override
  void initState() {
    super.initState();
    final pairs = widget.task.content['pairs'] as Map<String, dynamic>;
    _gurmukhiWords = pairs.keys.toList()..shuffle(Random());
    _englishWords = pairs.values.map((e) => e.toString()).toList()..shuffle(Random());
  }

  void _onMatch(String gurmukhi, String english) {
    final pairs = widget.task.content['pairs'] as Map<String, dynamic>;
    if (pairs[gurmukhi] == english) {
      setState(() {
        _completedGurmukhi.add(gurmukhi);
        _completedEnglish.add(english);
      });
      ref.read(audioServiceProvider).playSuccess();
      
      if (_completedGurmukhi.length == _gurmukhiWords.length) {
        Future.delayed(AppDurations.mediumSlow, widget.onComplete);
      }
    } else {
      HapticFeedback.heavyImpact();
      ref.read(audioServiceProvider).playFailure();
      widget.onIncorrect?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppInsets.card,
      child: Column(
        children: [
          const TaskHeader(
            title: UIStrings.matchingWordsInstruction,
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: Row(
              children: [
                // Gurmukhi words (Left)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _gurmukhiWords.map((word) {
                      final isCompleted = _completedGurmukhi.contains(word);
                      return Opacity(
                        opacity: isCompleted ? 0.5 : 1.0,
                        child: Draggable<String>(
                          data: word,
                          feedback: _WordTile(word: word, isFeedback: true),
                          childWhenDragging:
                              _WordTile(word: word, isDragging: true),
                          maxSimultaneousDrags: isCompleted ? 0 : 1,
                          child: GestureDetector(
                            onTap: () {
                              final mapping = widget.task.content['itemPool']
                                  as Map<String, dynamic>?;
                              final audioId = mapping?[word] as String? ?? '';
                              ref.read(audioServiceProvider).speak(audioId);
                            },
                            child: _WordTile(word: word),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: AppSpacing.xl),
                // English words (Right)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _englishWords.map((word) {
                      final isCompleted = _completedEnglish.contains(word);
                      return DragTarget<String>(
                        onWillAcceptWithDetails: (details) => !isCompleted,
                        onAcceptWithDetails: (details) => _onMatch(details.data, word),
                        builder: (context, candidateData, rejectedData) {
                          final isOver = candidateData.isNotEmpty;
                          return _WordTile(
                            word: word,
                            isEnglish: true,
                            isCompleted: isCompleted,
                            isTargeted: isOver,
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  final String word;
  final bool isEnglish;
  final bool isCompleted;
  final bool isTargeted;
  final bool isDragging;
  final bool isFeedback;

  const _WordTile({
    required this.word,
    this.isEnglish = false,
    this.isCompleted = false,
    this.isTargeted = false,
    this.isDragging = false,
    this.isFeedback = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    Color backgroundColor = isEnglish 
        ? scheme.secondaryContainer 
        : scheme.primaryContainer;
    
    if (isCompleted) backgroundColor = AppColors.successContainer;
    if (isTargeted) backgroundColor = scheme.tertiaryContainer;
    if (isDragging) backgroundColor = backgroundColor.withValues(alpha: AppOpacity.disabled);

    return Material(
      color: Colors.transparent,
      child: Container(
        width: isFeedback ? 140 : double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ms, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.ms),
          border: Border.all(
            color: isCompleted ? AppColors.success : (isTargeted ? scheme.tertiary : scheme.outlineVariant),
            width: isTargeted ? 3 : 1,
          ),
          boxShadow: isFeedback ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: AppOpacity.subtle),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ] : null,
        ),
        child: Center(
          child: Text(
            word,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isEnglish ? 18 : 22,
              fontWeight: FontWeight.bold,
              color: isCompleted ? AppColors.successDarker : (isEnglish ? scheme.onSecondaryContainer : scheme.onPrimaryContainer),
            ),
          ),
        ),
      ),
    );
  }
}
