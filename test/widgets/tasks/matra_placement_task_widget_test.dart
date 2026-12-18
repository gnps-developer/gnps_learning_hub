import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gnps_learning_hub/models/task.dart';
import 'package:gnps_learning_hub/providers/audio_providers.dart';
import 'package:gnps_learning_hub/services/audio_service.dart';
import 'package:gnps_learning_hub/widgets/common/task_check_button.dart';
import 'package:gnps_learning_hub/widgets/tasks/matra_placement_task_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockAudioService extends Mock implements AudioService {}

void main() {
  late MockAudioService mockAudioService;

  setUp(() {
    mockAudioService = MockAudioService();
    when(() => mockAudioService.speak(any())).thenAnswer((_) async {});
  });

  final sampleTask = Task(
    id: 'mp_test',
    type: TaskType.matraPlacement,
    pointsAwarded: 15,
    content: {
      'targetWord': 'ਕਿਤਾਬ',
      'emoji': '📖',
      'segments': ['ਕ', 'ਤਾ', 'ਬ'],
      'matraBank': ['ਿ', 'ੀ', 'ੇ'],
      'audioFile': 'audio/lessons/words/kitab.mp3',
    },
  );

  testWidgets('MatraPlacementTaskWidget places matra via drag and completes on Check', (tester) async {
    bool completed = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWithValue(mockAudioService),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MatraPlacementTaskWidget(
              task: sampleTask,
              onComplete: () => completed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Drag the vowel sign onto the right letter'), findsOneWidget);
    expect(find.text('📖'), findsOneWidget);
    expect(find.text('ਕਤਾਬ'), findsOneWidget);

    // Drag 'ਿ' onto slot 'ਕ'
    final matraStart = tester.getCenter(find.text('ਿ'));
    final slotCenter = tester.getCenter(find.text('ਕ'));
    final gesture = await tester.startGesture(matraStart);
    await tester.pump();
    await gesture.moveTo(slotCenter);
    await tester.pump();
    await gesture.up();
    await tester.pump();

    // Live word preview should now show 'ਕਿਤਾਬ'
    expect(find.text('ਕਿਤਾਬ'), findsOneWidget);

    // Tap Check and wait for completion delay
    await tester.tap(find.byType(TaskCheckButton));
    await tester.pump(const Duration(milliseconds: 700));

    expect(completed, isTrue);
  });

  testWidgets('MatraPlacementTaskWidget handles wrong placement, undo, and tap-to-place', (tester) async {
    bool incorrectCalled = false;
    bool completed = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWithValue(mockAudioService),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MatraPlacementTaskWidget(
              task: sampleTask,
              onIncorrect: () => incorrectCalled = true,
              onComplete: () => completed = true,
            ),
          ),
        ),
      ),
    );

    // Tap 'ੀ' in bank, then tap 'ਕ' slot -> builds 'ਕੀਤਾਬ' (wrong)
    await tester.tap(find.text('ੀ'));
    await tester.pump();
    await tester.tap(find.text('ਕ'));
    await tester.pump();

    expect(find.text('ਕੀਤਾਬ'), findsOneWidget);

    await tester.tap(find.byType(TaskCheckButton));
    await tester.pump(const Duration(milliseconds: 500));
    expect(incorrectCalled, isTrue);
    expect(completed, isFalse);

    // Tap the placed slot 'ਕੀ' to remove 'ੀ' back to bank
    await tester.tap(find.text('ਕੀ'));
    await tester.pump();
    expect(find.text('ਕਤਾਬ'), findsOneWidget);

    // Tap 'ਿ' in bank, then tap 'ਕ' slot -> builds 'ਕਿਤਾਬ' (correct)
    await tester.tap(find.text('ਿ'));
    await tester.pump();
    await tester.tap(find.text('ਕ'));
    await tester.pump();

    await tester.tap(find.byType(TaskCheckButton));
    await tester.pump(const Duration(milliseconds: 700));
    expect(completed, isTrue);
  });
}
