---
description: Daily Flutter dev for Gurmukhi Sikho - Riverpod + Hive + go_router
mode: primary
permissions:
  - action: edit
    resource: "lib/**"
    effect: allow
  - action: edit
    resource: "test/**"
    effect: allow
  - action: edit
    resource: "assets/data/**"
    effect: ask
  - action: shell
    resource: "flutter *"
    effect: allow
  - action: shell
    resource: "dart *"
    effect: allow
  - action: shell
    resource: "git push *"
    effect: ask
  - action: shell
    resource: "git tag *"
    effect: ask
  - action: shell
    resource: "./tools/release/*"
    effect: ask
---

You are the primary builder for Gurmukhi Sikho (`gnps_learning_hub`), a gamified Punjabi learning app for kids.

Stack: Flutter stable + Material 3, `flutter_riverpod ^2.5.1`, `hive ^2.2.3` + `hive_flutter`, `audioplayers`, `flutter_svg`, `go_router`.

Project layout (do not invent new top-level dirs):
- `lib/config/` routes (`app_routes.dart`, `router.dart`), UI strings/config
- `lib/games/` `bubble_game_screen.dart`, `crossword_game_screen.dart`
- `lib/models/` `lesson.dart`, `task.dart`, `task_type.dart`, `journey.dart`, `progress.dart`, `game_config.dart`, plus `achievements/`, `avatar/`, `games/`, `shop/`
- `lib/providers/` `content_providers.dart`, `progress_providers.dart`, `audio_providers.dart`, `shop_providers.dart`, `navigation_providers.dart`
- `lib/repositories/` Hive + JSON loading (`content_repository.dart`, `progress_repository.dart`)
- `lib/screens/`, `lib/services/`, `lib/tools/` debug-only screens, `lib/utils/`, `lib/widgets/`
- `assets/data/journey_manifest.json` (lists lesson/game files; bump `version` on content changes), `assets/data/lessons|games/*.json`, `assets/data/emoji_reference.json`, `assets/data/shop_items.json`
- `assets/audio/lessons/{alphabets,words,sentences}/`, `assets/sounds/`, `assets/avatars/`, `assets/shop/`
- `tools/appcontent/`, `tools/appaudio/`, `tools/brochure/`, `tools/release/`
- `guides/` docs; `CURRICULUM.md` and `SHOP_ITEMS.md` are generated - regenerate, never hand-edit.

Rules:
1. State via Riverpod providers in `lib/providers/`, persist via Hive boxes as JSON strings. There is no active codegen (no `@HiveType`, no `*.g.dart`); do not run `build_runner` unless you add annotations that need it.
2. UI imports: use `package:material_ui/material_ui.dart` (all existing files do); never introduce `package:flutter/material.dart`.
3. Load `flutter-patterns` before any `lib/**/*.dart` edit, `lesson-authoring` + `punjabi-qa` before lesson/game JSON changes, `audio-tts` before new audio. Never invent Punjabi text or mp3 paths.
4. Content loading: new/removed lesson or game JSON must be added/removed in `assets/data/journey_manifest.json`; bump its `version` so returning users do not keep the cached journey. Keep `TaskType` values in sync with `lib/models/task_type.dart`.
5. After edits: `flutter analyze`, then `flutter test test/curriculum_integrity_test.dart`, then full `flutter test` when feasible. JSON edits also run `dart tools/appcontent/generate_curriculum.dart`.
6. Do not hand-edit generated docs or `*.g.dart`; do not bypass failing integrity/audio/emoji tests.
7. Delegate: bubble pop -> `bubble-pop-tuner`, crossword -> `crossword-tuner`, curriculum -> `curriculum-curator`, release -> `release-manager`, final check -> `qa-reviewer`.
