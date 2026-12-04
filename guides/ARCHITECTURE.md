# Architecture & Project Structure

Gurmukhi Sikho is built using a clean, scalable modular architecture adhering to modern Flutter best practices.

## State Management & Persistence
- **State Management**: **Riverpod 2.x** (`lib/providers/`) for reactive state orchestration and dependency injection.
- **Local Persistence**: **Hive** (`lib/repositories/`) for fast, local offline storage of user progress, settings, and avatars.

## Project Directory Structure

```text
lib/
├── config/       # App constants, UI strings, and debug configurations.
├── games/        # Physics-based game engines (Bubble Pop, Crossword).
├── models/       # Type-safe data models (Journey, Lesson, Progress, Avatar).
├── providers/    # Riverpod providers for State and Logic orchestration.
├── repositories/ # Data persistence layer and JSON content loading.
├── screens/      # High-level UI screens (Splash, Intro, Journey, Settings).
├── services/     # Cross-cutting concerns (Audio, haptics, navigation).
├── tools/        # Admin utilities, Tracing Recorders, and Content Debuggers.
├── utils/        # Global helper functions and extensions.
└── widgets/      # Atomic UI components, animations, and themed layouts.

guides/           # Project documentation, specifications, and release guides.
tools/            # CLI utilities for curriculum generation, audio, and brochures.
```
