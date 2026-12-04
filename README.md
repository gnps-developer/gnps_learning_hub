# Gurmukhi Sikho 🌲🦁

Learn Punjabi through engaging, gamified lessons. Earn gems, build streaks, unlock arcade games, and customize your own avatar as you master Gurmukhi!

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.x-007ACC?style=for-the-badge&logo=dart&logoColor=white)](https://riverpod.dev)
[![Material 3](https://img.shields.io/badge/Material--3-6750A4?style=for-the-badge&logo=materialdesign&logoColor=white)](https://m3.material.io/)

---

## ✨ Key Features

### 🗺️ Learning Journey
- **Interactive Map**: A visual roadmap through a lush forest guiding students from letters to complex sentences.
- **Task Types**: Tracing (with checkpoint verification), Letter Matching, Spelling (drag-and-drop), Picture/Word matching, Fill in the Blank, and Sentence Building (`lib/models/task_type.dart`).

### 🎮 Arcade Games
- **Physics-Based Bubble Pop Engines**: Immersive gameplay to reinforce letter and word recognition (`bubble_game_screen.dart`, `crossword_game_screen.dart`).
- **Dynamic Progression**: Unlocks automatically via lesson milestones (Letter Bubbles after `lesson_tracing`, Word Bubbles after `lesson_matching_words`, Crossword after `lesson_arrange_sentence`).

### 🏆 Achievement & Personalization
- **Trophy Room**: Earn Bronze, Silver, and Gold trophies for mastering challenges.
- **Avatar Customizer & Shop**: SVG-based system for customizing Turbans, clothes, and accessories using earned "Gems". Stackable power-ups and cosmetics.

### 🔥 Engagement & UX
- **Daily Streaks**: Habit-forming tracking with streak protection.
- **Immersive Audio**: Google TTS (`tl=pa`) integrated with pre-rendered audio asset management.
- **Tactile Feedback**: Haptics and dynamic theming for a polished native experience.

👉 **[View Full Features Specification](guides/FEATURES.md)** | **[Curriculum Guide](guides/CURRICULUM.md)** | **[All Games Guide](guides/ALL_GAMES_GUIDE.md)**

---

## 🏗️ Architecture & Project Structure

The project uses **Riverpod 2.x** for state management and **Hive** for fast local persistence. 

👉 **[View Architecture & Project Structure Guide](guides/ARCHITECTURE.md)**

---

## 🚀 Getting Started & Setup

To clone, install dependencies, generate code adapters, and run the app:

👉 **[View Getting Started & Setup Guide](guides/GETTING_STARTED.md)**

---

## 🧪 Testing & Quality Assurance

To run automated test suites, curriculum integrity tests, and static analysis:

👉 **[View Testing & QA Guide](guides/TESTING_AND_QA.md)**

---

## 🛠️ Developer & CLI Tools

For documentation generation, audio bundling, and brochure exports, see the dedicated tool guide.

👉 **[View Developer & CLI Tools Guide](guides/DEVELOPER_TOOLS.md)**

---

## 🚀 Release Process

The project uses automated CI/CD via Codemagic and structured release scripts.

👉 **[View Release Lifecycle & Workflow Guide](guides/RELEASE_LIFECYCLE.md)**

---

## 🤝 Contributing

Want to contribute to Gurmukhi Sikho? Check out our contribution guidelines and workflows.

👉 **[View Contribution Guide](guides/CONTRIBUTING.md)**

---

Developed with ❤️ for GNPS.
