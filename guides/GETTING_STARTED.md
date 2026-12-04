# Getting Started & Setup

Follow this guide to set up your development environment, install dependencies, generate code adapters, and run **Gurmukhi Sikho**.

## Prerequisites
- **Flutter SDK**: [Install Flutter](https://docs.flutter.dev/get-started/install) (latest stable version).
- **Environment**: Android Studio (with Flutter plugin) or VS Code.
- **Chrome**: Required for generating PDF marketing brochures.

## Installation & Build Steps

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd gnps_learning_hub
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate Type-safe Adapters**:
   The project uses Hive for persistence. After modifying any models (`lib/models/*.dart`), run code generation:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Prepare Curriculum Data**:
   Ensure curriculum manifests and documentation are synchronized:
   ```bash
   dart tools/appcontent/generate_curriculum.dart
   ```

## Running the App
- **Standard Run**:
  ```bash
  flutter run
  ```
- **Release Mode (Recommended for Physics Games)**:
  *Note: Use `flutter run --release` for smooth 60fps performance on the 3D physics bubble pop engines.*
  ```bash
  flutter run --release
  ```
