import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_routes.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../models/journey.dart';
import '../models/lesson.dart';
import '../repositories/content_repository.dart';
import 'lesson_screen.dart';

class LessonLoaderScreen extends StatelessWidget {
  final String lessonId;

  const LessonLoaderScreen({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context) {
    final repo = ContentRepository();
    return FutureBuilder<Journey>(
      future: repo.getBundledJourney(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        }

        final journey = snapshot.data!;
        Lesson? lesson;
        try {
          lesson = journey.lessons.firstWhere((l) => l.id == lessonId);
        } catch (_) {
          lesson = null;
        }

        if (lesson == null) {
          return Scaffold(
            appBar: AppBar(title: const Text(UIStrings.errorTitle)),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    UIStrings.lessonNotFound(lessonId),
                    style: const TextStyle(fontSize: AppFontSizes.xl),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.journey),
                    child: const Text(UIStrings.goToHome),
                  ),
                ],
              ),
            ),
          );
        }

        return LessonScreen(lesson: lesson, journey: journey);
      },
    );
  }
}
