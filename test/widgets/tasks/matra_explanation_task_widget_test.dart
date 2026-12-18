import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gnps_learning_hub/models/task.dart';
import 'package:gnps_learning_hub/providers/audio_providers.dart';
import 'package:gnps_learning_hub/services/audio_service.dart';
import 'package:gnps_learning_hub/widgets/tasks/matra_explanation_task_widget.dart';
import 'package:mocktail/mocktail.dart';

class MockAudioService extends Mock implements AudioService {}

void main() {
  late MockAudioService mockAudioService;

  setUp(() {
    mockAudioService = MockAudioService();
    when(() => mockAudioService.speak(any())).thenAnswer((_) async {});
  });

  final sampleTask = Task(
    id: 'vs_test',
    type: TaskType.matraExplanation,
    pointsAwarded: 10,
    content: {
      'matra': 'ਿ',
      'displayMatra': 'ਕਿ',
      'name': 'Sihari (ਸਿਹਾਰੀ)',
      'description': "Short 'i' sound.",
      'audioFile': 'audio/lessons/vowels/sihari.mp3',
      'examples': [
        {
          'consonant': 'ਕ',
          'syllable': 'ਕਿ',
          'word': 'ਕਿਤਾਬ',
          'transliteration': 'Kitab',
          'meaning': 'Book',
          'emoji': '📖',
          'audioFile': 'audio/lessons/words/kitab.mp3',
        },
      ],
    },
  );

  testWidgets('MatraExplanationTaskWidget renders intro mode without auto-playing matra audio', (tester) async {
    bool completed = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWithValue(mockAudioService),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MatraExplanationTaskWidget(
              task: sampleTask,
              onComplete: () => completed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Sihari (ਸਿਹਾਰੀ)'), findsOneWidget);
    expect(find.text('ਕਿ'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    verifyNever(() => mockAudioService.speak(any()));

    // Tap example speaker button
    await tester.tap(find.byIcon(Icons.campaign));
    verify(() => mockAudioService.speak('audio/lessons/words/kitab.mp3')).called(1);

    await tester.tap(find.text('Next'));
    expect(completed, isTrue);
  });

  testWidgets('MatraExplanationTaskWidget in hint mode shows Got it and skips auto-play', (tester) async {
    bool closed = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWithValue(mockAudioService),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MatraExplanationTaskWidget(
              task: sampleTask,
              isHintMode: true,
              onComplete: () => closed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    await tester.pump(const Duration(milliseconds: 400));
    verifyNever(() => mockAudioService.speak(any()));

    await tester.tap(find.text('Got it'));
    expect(closed, isTrue);
  });
}
