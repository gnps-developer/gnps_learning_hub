# Developer & CLI Tools

The repository includes a robust suite of custom Dart CLI tools located in `tools/` to maintain curriculum integrity, generate audio assets, and produce marketing brochures.

## 📊 Curriculum & Content Generators
- **Curriculum Overview Generator**: Updates `guides/CURRICULUM.md` based on current lesson JSON manifests.
  ```bash
  dart tools/appcontent/generate_curriculum.dart
  ```
- **Shop Catalog Generator**:
  ```bash
  dart tools/appcontent/generate_shop_catalog.dart
  ```

## 🔊 Audio Asset Generator
To ensure reliable pronunciation across all devices without relying solely on real-time system TTS:
- **Generate All Audio**:
  ```bash
  dart tools/appaudio/generate_audio.dart
  ```
- **Generate Specific Lessons**:
  ```bash
  dart tools/appaudio/generate_audio.dart lesson_tracing lesson_spelling
  ```

## 📄 Brochure & One-Pager PDF Export
Generates professional promotional materials using headless Chrome rendering.

- **Requirements**: Google Chrome or Chromium installed on the host machine.
- **Generate Full Brochure**:
  ```bash
  dart tools/brochure/generate_full_brochure.dart
  ```
- **Generate One-Pager Flyer**:
  ```bash
  dart tools/brochure/generate_one_pager.dart
  ```
  *(Output PDFs are saved to `exports/brochure/`)*
