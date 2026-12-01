import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gnps_learning_hub/widgets/common/web_portrait_wrapper.dart';

void main() {
  testWidgets('WebPortraitWrapper renders child widget', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WebPortraitWrapper(
          child: Text('Test Child'),
        ),
      ),
    );

    expect(find.text('Test Child'), findsOneWidget);
  });

  testWidgets('WebPortraitWrapper applies 3:4 ratio on landscape screen sizes by default', (tester) async {
    // Set screen to landscape dimensions (1920x1080)
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    late Size capturedSize;

    await tester.pumpWidget(
      MaterialApp(
        home: WebPortraitWrapper(
          child: Builder(
            builder: (context) {
              capturedSize = MediaQuery.sizeOf(context);
              return const Text('Landscape Test');
            },
          ),
        ),
      ),
    );

    // Expected width = height (1080) * 3 / 4 = 810.0
    const expectedWidth = 1080.0 * (3.0 / 4.0);
    expect(capturedSize.width, closeTo(expectedWidth, 0.1));
    expect(capturedSize.height, equals(1080.0));
  });

  testWidgets('WebPortraitWrapper uses 100% width on portrait screen sizes', (tester) async {
    // Set screen to portrait dimensions (400x800)
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    late Size capturedSize;

    await tester.pumpWidget(
      MaterialApp(
        home: WebPortraitWrapper(
          child: Builder(
            builder: (context) {
              capturedSize = MediaQuery.sizeOf(context);
              return const Text('Portrait Test');
            },
          ),
        ),
      ),
    );

    expect(capturedSize.width, equals(400.0));
    expect(capturedSize.height, equals(800.0));
  });
}
