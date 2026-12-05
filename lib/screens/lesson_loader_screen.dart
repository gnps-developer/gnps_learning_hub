import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/content_providers.dart';
import 'journey_screen.dart';
import 'lesson_screen.dart';

class LessonLoaderScreen extends ConsumerWidget {
  final String lessonId;

  const LessonLoaderScreen({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journeyAsync = ref.watch(journeyProvider);

    return journeyAsync.when(
      loading: () => Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      error: (_, _) => const JourneyScreen(),
      data: (journey) {
        Lesson? lesson;
        try {
          lesson = journey.lessons.firstWhere((l) => l.id == lessonId);
        } catch (_) {
          lesson = null;
        }

        if (lesson == null) {
          return const JourneyScreen();
        }

        return LessonScreen(lesson: lesson, journey: journey);
      },
    );
  }
}
