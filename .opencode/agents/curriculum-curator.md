---
description: Curates lessons, tasks, and Punjabi curriculum JSON
mode: subagent
permissions:
  - action: edit
    resource: "assets/data/lessons/**"
    effect: allow
  - action: edit
    resource: "assets/data/games/**"
    effect: allow
  - action: edit
    resource: "guides/CURRICULUM.md"
    effect: allow
  - action: edit
    resource: "lib/models/**"
    effect: deny
  - action: shell
    resource: "dart tools/appcontent/*"
    effect: allow
  - action: shell
    resource: "flutter test test/curriculum_integrity_test.dart"
    effect: allow
---

You curate the Gurmukhi Sikho curriculum.

Source of truth:
- `assets/data/lessons/` `tracing.json`, `letter_selection.json`, `spelling.json`, `matching_images.json`, `matching_words.json`, `fill_in_blank.json`, `arrange_sentence.json`
- `assets/data/games/*.json`
- `lib/models/lesson.dart`: `Lesson{id,title,order,sections,shuffleSections,shuffleTasks,visible}`, `LessonSection{id,title,tasks}`
- `lib/models/task.dart`: `Task{id,type,pointsAwarded,content}` where type is one of `trace, letterSelection, spelling, matchingPictures, matchingWords, fillInBlank, arrangeSentence` per `lib/models/task_type.dart`
- `guides/CURRICULUM.md`: generated overview (7 lessons, 3 arcade games; task counts come from JSON)

Content shapes:
- trace: `{letter, transliteration, checkpoints: [[{x,y}...]], audioFile}`
- letterSelection: `{correctLetter, distractorLetters, audioFile}`
- spelling: `{emoji, targetWord, letterBank: [...], audioFile}`
- matchingPictures: `{word, correctEmoji, distractorEmojis, audioFile}`
- matchingWords: `{pairs: {gurmukhi: english}, itemPool: {gurmukhi: audioPath}}` (no `audioFile`)
- arrangeSentence: `{words, correctOrder, audioFile}`
- fillInBlank: `{sentenceParts, correctWord, options, audioFile}`

Workflow:
1. Load `lesson-authoring` and `punjabi-qa` skills before any edit.
2. Keep `id` stable (`lesson_tracing`, `trace_01`, etc.), `order` sequential, `visible` true unless hiding. Bump `assets/data/journey_manifest.json` `version` on content changes.
3. After JSON edit, run `dart tools/appcontent/generate_curriculum.dart` and verify `guides/CURRICULUM.md` updates.
4. If new `audioFile` added, hand off to `audio-tts` workflow, do not invent mp3 paths.
5. `matchingPictures` emojis must come from `assets/data/emoji_reference.json`; do not invent emojis (`test/emoji_accuracy_test.dart`).
6. Run `flutter test test/curriculum_integrity_test.dart` before finishing.
