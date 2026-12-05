# Release Lifecycle & Workflow

This document visualizes the end-to-end development, verification, and deployment pipeline for **Gurmukhi Sikho**.

## High-Level Architecture

```mermaid
graph TD
    %% Roles
    Dev[Developer]

    %% Feature Branches & Git
    Dev -->|New Feature| Feature[Feature Branch]
    Feature -->|Pull Request / Merge| Develop(develop branch)
    Dev -->|Bug Fixes| Develop
    
    %% CI/CD
    subgraph CI ["Codemagic CI/CD (Auto-Triggered on Push to Develop)"]
        Verify[Analyze & Test]
        GenBrochure[Generate Brochures]
        BuildAndroid[Build Android AAB]
        BuildIOS[Build iOS Bundle]
        BuildWeb[Build Web Bundle]
    end

    Develop -->|Auto-Trigger on Push| Verify
    
    Verify --> GenBrochure
    Verify --> BuildAndroid
    Verify --> BuildIOS
    BuildWeb --> BuildWeb

    %% Deployment & Artifacts
    subgraph Targets ["Publishing Targets (Internal Testing Track)"]
        Web(GitHub Pages / Web App)
        PDF(PDF Exports)
        GooglePlay(Google Play Store Internal)
        AppleAppStore(Apple App Store TestFlight)
    end

    BuildWeb -->|Auto-Push| WebRepo(gurmukhi-sikho-webapp repo)
    WebRepo --> Web
    
    GenBrochure -->|Downloadable| PDF
    
    BuildAndroid -->|Auto-Publish| GooglePlay
    BuildIOS -->|Auto-Publish| AppleAppStore

    %% Signoff & Condition Loop
    GooglePlay --> Signoff{Internal Testing Review}
    AppleAppStore --> Signoff
    
    Signoff -->|Bugs Found: Push Fixes| Dev
    Signoff -->|Passed: Cut Release| PrepRelease[Run ./tools/release/prepare_release.sh v1.0.X]

    %% Release & Finalization
    PrepRelease -->|Tag & Release Verification| FinishRelease[Run ./tools/release/finish_release.sh]
    FinishRelease -->|Fast-Forward Merge| Main(main branch)
```

## Component Breakdown

### 1. Feature Branches & Integration
- **Action:** Developers create dedicated feature branches for new changes and merge them via Pull Requests into the `develop` branch.
- **Bug Fixes:** Direct bug fixes can also be pushed to `develop`.

### 2. Verification & Internal Deployment Phase (CI/CD)
When code is pushed or merged into the `develop` branch, Codemagic automatically triggers:
- **Analyze & Test**: Logic validation and code quality checks (`flutter analyze`, `flutter test`).
- **Curriculum Integrity**: Scans all JSON data to ensure puzzles are solvable and audio exists.
- **Auto-Publish to Internal Tracks**: Signed binaries are automatically published to Google Play Internal Testing and Apple App Store TestFlight, while the web app updates live.

### 3. Internal Testing & Feedback Loop
- Dogfood and validate the build internally.
- **If bugs are found:** The loop routes back to the developer to implement fixes and push them directly to the `develop` branch.
- **If internal testing passes:** Proceed to Step 4.

### 4. Release Preparation (`prepare_release.sh`)
- Preparation is structured into 2 distinct steps:
  - **Step 1 (Analysis, Testing & Draft Release Notes):** Can be run from **any branch** (e.g. feature or test branches). Runs local static analysis, curriculum integrity checks, full test suite, and AI release notes generation into `exports/release_notes_draft.txt` with distinct **Functional Changes** and **Technical Changes** sections.
  - **Step 2 (Tagging & Publishing):** Strictly requires the `develop` branch to create and push the release tag.
- **Workflow:** Running `./tools/release/prepare_release.sh` without a version tag runs Step 1 on your current branch. Provide a version tag (e.g. `./tools/release/prepare_release.sh v1.0.X`) while on `develop` to run both Step 1 and Step 2.

### 5. Release Finalization (`finish_release.sh`)
- Run `./tools/release/finish_release.sh` to merge the verified code from `develop` into `main` to establish the new production baseline once stores are live.

---
