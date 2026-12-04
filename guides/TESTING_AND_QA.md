# Testing & Quality Assurance

The codebase enforces strict content and structural invariants through automated test suites and static analysis.

## Running Tests
- **Curriculum Integrity Test (Critical)**:
  ```bash
  flutter test test/curriculum_integrity_test.dart
  ```
- **Audio Assets Test**:
  ```bash
  flutter test test/audio_assets_test.dart
  ```
- **Full Test Suite**:
  ```bash
  flutter test
  ```
- **Single Widget Test Example**:
  ```bash
  flutter test test/widgets/tasks/spelling_task_widget_test.dart
  ```

## Static Analysis
- **Flutter Analyze**:
  ```bash
  flutter analyze
  ```
