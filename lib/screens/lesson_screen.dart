import 'dart:math';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/reward_config.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../models/journey.dart';
import '../models/lesson.dart';
import '../models/task.dart';
import '../providers/audio_providers.dart';
import '../providers/progress_providers.dart';
import '../widgets/confetti/confetti_overlay.dart';
import '../widgets/journey/current_lesson_banner.dart';
import '../widgets/journey/reward_burst_overlay.dart';
import '../widgets/tasks/arrange_sentence_task_widget.dart';
import '../widgets/tasks/fill_in_blank_task_widget.dart';
import '../widgets/tasks/letter_selection_task_widget.dart';
import '../widgets/tasks/matching_pictures_task_widget.dart';
import '../widgets/tasks/matching_words_task_widget.dart';
import '../widgets/tasks/matra_explanation_task_widget.dart';
import '../widgets/tasks/matra_placement_task_widget.dart';
import '../widgets/tasks/spelling_task_widget.dart';
import '../widgets/tasks/trace_task_widget.dart';

class LessonScreen extends ConsumerStatefulWidget {
  final Lesson lesson;
  final Journey journey;

  const LessonScreen({super.key, required this.lesson, required this.journey});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  late final List<Task> _sessionTasks;
  final Map<String, LessonSection> _taskToSection = {};
  int _taskIndex = 0;
  int _pointsEarned = 0;
  bool _showingSuccess = false;

  final GlobalKey _starIconKey = GlobalKey();
  final GlobalKey<ConfettiOverlayState> _confettiKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _buildSession();
  }

  void _buildSession() {
    final progress = ref.read(progressProvider).value;
    if (progress == null) {
      _sessionTasks = widget.lesson.allTasks;
      return;
    }

    // 1. Identify which sections to include.
    // If some are incomplete, only show those. If all are complete, show all (replay).
    var targetSections = widget.lesson.sections
        .where((s) => !progress.completedSectionIds.contains(s.id))
        .toList();

    if (targetSections.isEmpty) {
      targetSections = List.from(widget.lesson.sections);
    }

    // 2. Shuffle sections if configured.
    if (widget.lesson.shuffleSections) {
      targetSections.shuffle(Random());
    }

    // 3. Assemble tasks and build the ID -> Section lookup.
    final List<Task> flattened = [];
    for (final section in targetSections) {
      final tasks = List<Task>.from(section.tasks);
      if (widget.lesson.shuffleTasks) {
        tasks.shuffle(Random());
      }
      for (final t in tasks) {
        flattened.add(t);
        _taskToSection[t.id] = section;
      }
    }

    _sessionTasks = flattened;
    _taskIndex = 0;
  }

  void _onTaskComplete(Task task) async {
    _pointsEarned += task.pointsAwarded;

    if (task.type == TaskType.matraExplanation) {
      ref.read(audioServiceProvider).playGemEarned();
    } else {
      ref.read(audioServiceProvider).playSuccess();

      setState(() => _showingSuccess = true);
      await Future.delayed(AppDurations.transition);

      if (!mounted) return;
      setState(() => _showingSuccess = false);
    }

    final currentSection = _taskToSection[task.id]!;

    // A section is complete if:
    // 1. This task was the last one in _sessionTasks (lesson complete)
    // 2. The NEXT task belongs to a DIFFERENT section.
    final isLastTaskInSession = _taskIndex + 1 == _sessionTasks.length;
    final nextTaskBelongsToNewSection = !isLastTaskInSession &&
        _taskToSection[_sessionTasks[_taskIndex + 1].id]?.id !=
            currentSection.id;

    if (isLastTaskInSession || nextTaskBelongsToNewSection) {
      await _handleSectionComplete(currentSection, isLastTaskInSession);
    } else {
      setState(() => _taskIndex++);
    }
  }

  Future<void> _handleSectionComplete(
    LessonSection section,
    bool isLastInLesson,
  ) async {
    ref.read(audioServiceProvider).playGemEarned();
    // Burst reward icons from the center of the screen
    final screenSize = MediaQuery.sizeOf(context);
    final origin = Offset(screenSize.width / 2, screenSize.height / 2);

    await showRewardBurst(
      context: context,
      origin: origin,
      targetKey: _starIconKey,
      icon: RewardConfig.icon,
      color: RewardConfig.color,
      count: 8,
    );

    if (!mounted) return;

    // Persist progress for this section
    await ref
        .read(progressProvider.notifier)
        .completeSection(
          journey: widget.journey,
          lessonId: widget.lesson.id,
          sectionId: section.id,
          points: _pointsEarned,
        );

    // Capture this section's points before resetting for the next one,
    // so the dialogs below always show the right number.
    final sectionPoints = _pointsEarned;
    _pointsEarned = 0;

    if (isLastInLesson) {
      ref.read(audioServiceProvider).playLessonCompleted();
      _confettiKey.currentState?.play();
      if (mounted) _showCompletionDialog(sectionPoints);
    } else {
      if (mounted) _showSectionCompletionDialog(section, sectionPoints);
    }
  }

  void _onTaskIncorrect() {
    final progress = ref.read(progressProvider).value;
    if (progress?.hapticsEnabled ?? true) {
      HapticFeedback.heavyImpact();
    }
    ref.read(audioServiceProvider).playFailure();
  }

  void _showSectionCompletionDialog(LessonSection section, int pointsEarned) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(UIStrings.sectionComplete(section.title)),
        content: Text(
          UIStrings.sectionCompleteMessage(
            pointsEarned,
            RewardConfig.labelPlural,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.pop(); // close dialog
              context.pop(); // back to journey
            },
            child: const Text(UIStrings.backToJourney),
          ),
          FilledButton(
            onPressed: () {
              context.pop(); // close dialog
              setState(
                () => _taskIndex++,
              ); // move to next task (start of next section)
            },
            child: const Text(UIStrings.continueLabel),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog(int pointsEarned) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text(UIStrings.lessonCompleteTitle),
        content: Text(
          UIStrings.lessonCompleteMessage(
            pointsEarned,
            RewardConfig.labelPlural,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.pop();
              context.pop();
            },
            child: const Text(UIStrings.continueLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildTask(Task task) {
    switch (task.type) {
      case TaskType.trace:
        return TraceTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
      case TaskType.spelling:
        return SpellingTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
      case TaskType.matchingPictures:
        return MatchingPicturesTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
      case TaskType.arrangeSentence:
        return ArrangeSentenceTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
      case TaskType.fillInBlank:
        return FillInBlankTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
      case TaskType.letterSelection:
        return LetterSelectionTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
      case TaskType.matchingWords:
        return MatchingWordsTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
      case TaskType.matraExplanation:
        return MatraExplanationTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
      case TaskType.matraPlacement:
        return MatraPlacementTaskWidget(
          task: task,
          onComplete: () => _onTaskComplete(task),
          onIncorrect: _onTaskIncorrect,
        );
    }
  }

  Task? _findHintTaskForCurrentPosition(Task currentTask) {
    if (currentTask.type == TaskType.matraExplanation) return null;
    final currentSectionId = _taskToSection[currentTask.id]?.id;
    if (currentSectionId == null) return null;

    for (int i = _taskIndex - 1; i >= 0; i--) {
      final candidate = _sessionTasks[i];
      if (_taskToSection[candidate.id]?.id != currentSectionId) break;
      if (candidate.type == TaskType.matraExplanation) return candidate;
    }

    final section = _taskToSection[currentTask.id];
    if (section != null) {
      for (final candidate in section.tasks) {
        if (candidate.type == TaskType.matraExplanation) return candidate;
      }
    }
    return null;
  }

  void _showHintSheet(Task hintTask) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xxl),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.75,
          child: MatraExplanationTaskWidget(
            task: hintTask,
            isHintMode: true,
            onComplete: () => Navigator.of(sheetContext).pop(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_sessionTasks.isEmpty) {
      return const Scaffold(
        body: Center(child: Text(UIStrings.noTasksMessage)),
      );
    }

    final task = _sessionTasks[_taskIndex];
    final progressAsync = ref.watch(progressProvider);

    final currentSectionTitle = _taskToSection[task.id]?.title;
    final hintTask = _findHintTaskForCurrentPosition(task);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            progressAsync.when(
              data: (progress) => CurrentLessonBanner(
                lessonTitle: widget.lesson.title,
                sectionTitle: currentSectionTitle,
                taskIndex: _taskIndex,
                totalTasks: _sessionTasks.length,
                streak: progress.currentStreak,
                points: progress.totalPoints,
                onBack: () => context.pop(),
                onTapHint: hintTask != null ? () => _showHintSheet(hintTask) : null,
                iconKey: _starIconKey,
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: KeyedSubtree(
                      key: ValueKey(task.id),
                      child: _buildTask(task),
                    ),
                  ),
                  if (_showingSuccess)
                    Container(
                      color: Colors.white.withValues(alpha: AppOpacity.high),
                      child: Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: AppDurations.mediumPlus,
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            return Transform.scale(scale: value, child: child);
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: AppIconSizes.colossal,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                UIStrings.correctLabel,
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Positioned.fill(child: ConfettiOverlay(key: _confettiKey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
