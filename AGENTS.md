# AGENTS.md - Gurmukhi Sikho

Flutter stable + Riverpod 2.x + Hive + go_router. Entry `lib/main.dart`: `ProviderScope`, portrait-only, `Hive.initFlutter()`; navigation comes from `routerProvider` in `lib/config/router.dart`. Web builds are constrained to a 3:4 portrait frame (`WebPortraitWrapper`).

## Context & Token Efficiency (Local 64K Model Rules)
- **Never read, create, or hand-edit generated/build output** (`*.g.dart`, `*.freezed.dart`, `build/`, `.dart_tool/`); see `.aiexclude`.
- **Keep edits and replies surgical:** show only the modified widget, provider, or function with brief surrounding context, never whole multi-hundred-line files.
- **Read targeted slices** (`lib/models/`, `lib/providers/`, one JSON file) rather than scanning `assets/` or generated trees.
- **Keep tool outputs lean:** run targeted tests before the full suite.

## Commands (order matters)
- Setup: `flutter pub get`
- Verify: `flutter analyze` -> `flutter test test/curriculum_integrity_test.dart` -> `flutter test` (same order as the release script).
- Single widget test: `flutter test test/widgets/tasks/spelling_task_widget_test.dart`
- **No active codegen:** models are plain Dart and Hive boxes store JSON strings (no `@HiveType`, no `*.g.dart`). Only run `dart run build_runner build --delete-conflicting-outputs` if you add annotations that need it; otherwise it does nothing.
- Physics perf: `flutter run --release` (Bubble Pop stutters in debug).
- Docs/catalog (generated, do not hand-edit outputs): `dart tools/appcontent/generate_curriculum.dart` -> `guides/CURRICULUM.md`; `dart tools/appcontent/generate_shop_catalog.dart` -> `guides/SHOP_ITEMS.md`.
- Audio (Google TTS `tl=pa`, needs network; scans JSON `audioFile` paths): `dart tools/appaudio/generate_audio.dart`; filter by lesson id `... lesson_tracing lesson_spelling`; one-off `... --word "ਸਤਿਨਾਮ" --path "audio/lessons/words/satnam.mp3"`; add `--force` to overwrite.
- Emoji sync: `dart tools/sync_emoji_lessons.dart` rewrites `matching_images.json` from `assets/data/emoji_reference.json`.
- Brochures (requires Chrome): `dart tools/brochure/generate_full_brochure.dart`, `dart tools/brochure/generate_one_pager.dart` -> `exports/brochure/`.
- Release: must be on `develop`; `./tools/release/prepare_release.sh [v1.0.X]` (Step 1 runs analyze, integrity, full tests, and AI-reviewed release notes with functional & technical sections; with version tag `v1.0.X`: tags+pushes); after store sign-off `./tools/release/finish_release.sh` (ff-only `develop` -> `main`). Codemagic runs on every `develop` push: analyze + test + brochure + AAB/APK/IPA + web (`--base-href /gurmukhi-sikho-webapp/`) deployed to the separate `gurmukhi-sikho-webapp` repo. CI overrides versions with `1.0.$PROJECT_BUILD_NUMBER`; pubspec version is not the release source of truth.

## Architecture
- Layers: `lib/config` (routes, UI config/strings), `screens`, `widgets`, `providers` (Riverpod), `repositories` (Hive + JSON loading), `services` (audio/haptics/navigation), `models`, `games`, `tools` (debug-only screens), `utils`. No new top-level `lib/` dirs.
- **UI imports:** use `package:material_ui/material_ui.dart` like every other file; do not introduce `package:flutter/material.dart`.
- Content loading: `ContentRepository` reads `assets/data/journey_manifest.json`, which explicitly lists lesson/game files. Adding/removing a JSON file requires updating the manifest; also bump manifest `version` or returning users keep the cached `content_cache` journey.
- Hive boxes: `progress` (single JSON string; no cloud sync, uninstall wipes it) and `content_cache`.
- Games: `lib/games/bubble_game_screen.dart`, `crossword_game_screen.dart`; unlocks via `GameConfig.unlockAfterLessonId` - `lesson_tracing` (Letter Bubbles), `lesson_matching_words` (Word Bubbles), `lesson_arrange_sentence` (Crossword).
- Economy: models in `lib/models/avatar/`, `lib/models/shop/`; state in `shop_providers.dart`; SVGs under `assets/avatars/`, `assets/shop/`. Power-ups are `stackable: true`; cosmetics default to non-stackable.

## Content invariants (tests enforce - do not bypass)
- `test/curriculum_integrity_test.dart`: `audioFile` required except `matchingWords` (needs non-empty `itemPool`); no null/empty/whitespace-padded strings; `spelling.targetWord` buildable from `letterBank` (longest-tile-first); correct answer absent from `letterSelection.distractorLetters` and `matchingPictures.distractorEmojis`; `matchingWords` English values unique; `fillInBlank.options` contains `correctWord`; `arrangeSentence.words.length == correctOrder.length`; crossword answers exist in `itemPool`.
- `test/audio_assets_test.dart`: strict 1:1 between JSON-referenced mp3s and `assets/audio/` (no missing, no extras); every audio directory listed in `pubspec.yaml`; `assets/sounds/` contains exactly success, failure, gem_earned, lesson-completed, game_won, game_over.
- `test/emoji_accuracy_test.dart`: `matchingPictures` emojis must match `assets/data/emoji_reference.json` (source of truth); do not invent emojis.
- Punjabi: Gurmukhi U+0A00-U+0A7F only; `trace` needs `letter` + `transliteration`; `audioFile` paths lowercase e.g. `audio/lessons/words/cat.mp3`.
- `TaskType`: `trace, letterSelection, spelling, matchingPictures, matchingWords, fillInBlank, arrangeSentence` (`lib/models/task_type.dart`).

## OpenCode
- Default agent `gurmukhi-builder` (`.opencode/opencode.jsonc`). Subagents: `curriculum-curator`, `bubble-pop-tuner`, `crossword-tuner`, `qa-reviewer` (read-only), `release-manager`.
- Skills in `.opencode/skills/`: `flutter-patterns`, `lesson-authoring`, `punjabi-qa`, `audio-tts`, `bubble-pop-tuner`, `avatar-shop`, `release-brochure`. Load before touching that domain.
