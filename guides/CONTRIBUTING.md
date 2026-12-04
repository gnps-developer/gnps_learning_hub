# Contributing to Gurmukhi Sikho 🌲🦁

Thank you for your interest in contributing to **Gurmukhi Sikho**! Whether you are fixing bugs, adding new curriculum content, tuning physics games, or improving accessibility, your contributions are greatly appreciated.

Please follow these guidelines to ensure a smooth development and review process.

---

## 🛠️ Development Workflow

1. **Fork & Branch**:
   - Create a feature branch off `develop` (e.g., `feature/my-new-feature` or `bugfix/issue-123`).
2. **Setup Environment**:
   - Follow the instructions in [GETTING_STARTED.md](GETTING_STARTED.md) to set up Flutter and dependencies.
3. **Make Atomic Changes**:
   - Keep pull requests focused on a single feature, bugfix, or refactor.
   - Follow existing patterns: **Riverpod 2.x** for state, **Hive** for persistence, and **Material 3** for styling.

---

## ⚠️ Content & Code Invariants

Before submitting code, ensure you respect project invariants:
- **Models & Code Generation**: If you modify any models in `lib/models/`, never hand-edit generated files (`*.g.dart`, `*.freezed.dart`). Instead, run:
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```
- **Curriculum Integrity**: All new lessons and tasks must pass integrity tests. Run:
  ```bash
  flutter test test/curriculum_integrity_test.dart
  ```
- **Audio Assets**: Ensure every task with audio has a valid lowercase `.mp3` path under `assets/audio/` or generate them using:
  ```bash
  dart tools/appaudio/generate_audio.dart
  ```

---

## 🧪 Testing & Validation

Before opening a Pull Request, run the full validation suite locally:
1. **Static Analysis**:
   ```bash
   flutter analyze
   ```
2. **Automated Tests**:
   ```bash
   flutter test
   ```

---

## 🚀 Submitting Your Pull Request

1. Push your branch to your fork.
2. Open a Pull Request targeting the **`develop`** branch.
3. Ensure all CI/CD checks pass on Codemagic.
4. Request review from maintainers.
