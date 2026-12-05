#!/bin/bash

# Release Preparation Script
# Usage: ./tools/release/prepare_release.sh [version_tag] [options]
#   or:  ./tools/release/prepare_release.sh [options] [version_tag]
#
# Behavior:
#   - Step 1 (Analysis, Tests, Draft Notes): Runs on ANY branch.
#   - Step 2 (Tagging & Pushing): Strictly requires the 'develop' branch.
#
# Options:
#   --step1                 Run Step 1 only (Analysis, Tests, Draft Notes).
#   --step2, --tag-only     Run Step 2 only (Git Tag and Push; requires develop branch & version tag).
#   -h, --help              Show help instructions.

# Ensure Flutter SDK is in PATH
export PATH="$PATH:/mnt/3d9b2c75-dfac-4181-845e-cb20984482e8/DevTools/flutter/bin"

VERSION=""
EXPLICIT_STEP1=false
EXPLICIT_STEP2=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        --step1|--step-1)
            EXPLICIT_STEP1=true
            shift
            ;;
        --step2|--step-2|--tag-only)
            EXPLICIT_STEP2=true
            shift
            ;;
        -h|--help)
            echo "Usage: ./tools/release/prepare_release.sh [vX.Y.Z] [options]"
            echo ""
            echo "Behavior:"
            echo "  ./tools/release/prepare_release.sh           Run analysis, tests & draft notes on any branch."
            echo "  ./tools/release/prepare_release.sh v1.0.X    Run analysis & tests, then tag v1.0.X on develop."
            echo ""
            echo "Options:"
            echo "  --step1                 Run Step 1 only (Analysis, Tests, Draft Release Notes)."
            echo "  --step2, --tag-only     Run Step 2 only (Git Tag & Push; requires develop branch & version tag)."
            echo "  -h, --help              Show this help message."
            exit 0
            ;;
        *)
            if [ -z "$VERSION" ]; then
                VERSION="$1"
            else
                echo "❌ Error: Unknown argument '$1'"
                echo "Run './tools/release/prepare_release.sh --help' for usage."
                exit 1
            fi
            shift
            ;;
    esac
done

# Determine steps to run
RUN_STEP1=true
RUN_STEP2=false

if [ "$EXPLICIT_STEP1" = true ]; then
    RUN_STEP1=true
    RUN_STEP2=false
elif [ "$EXPLICIT_STEP2" = true ]; then
    RUN_STEP1=false
    RUN_STEP2=true
elif [ -n "$VERSION" ]; then
    RUN_STEP2=true
fi

# Step 2 validation
if [ "$RUN_STEP2" = true ] && [ -z "$VERSION" ]; then
    echo "❌ Error: Tagging requires a version tag (e.g. ./tools/release/prepare_release.sh v1.0.0)"
    exit 1
fi

# Step 1: Analysis, Testing, and Release Notes Draft (Allowed on any branch)
if [ "$RUN_STEP1" = true ]; then
    echo "=========================================="
    echo "📋 Step 1: Analysis, Testing & Draft Notes"
    echo "=========================================="

    CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
    echo "ℹ️  Current branch: $CURRENT_BRANCH"

    # 1. Run Static Analysis
    echo "🔍 Running Flutter Static Analysis..."
    flutter analyze
    if [ $? -ne 0 ]; then
        echo "❌ Error: Static analysis failed. Fix linter errors before releasing."
        exit 1
    fi
    echo "✅ Static analysis passed."

    # 2. Run Curriculum Integrity Tests
    echo "🔍 Running Curriculum Integrity Audit..."
    flutter test test/curriculum_integrity_test.dart
    if [ $? -ne 0 ]; then
        echo "❌ Error: Integrity tests failed. Fix the data before releasing."
        exit 1
    fi
    echo "✅ Integrity tests passed."

    # 3. Run Full Test Suite
    echo "🔍 Running Full Test Suite..."
    flutter test
    if [ $? -ne 0 ]; then
        echo "❌ Error: Full test suite failed. Fix failing tests before releasing."
        exit 1
    fi
    echo "✅ Full test suite passed."

    # 4. Generate AI-reviewed draft release notes
    LAST_TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "HEAD")
    echo "📝 Generating AI-reviewed draft release notes since $LAST_TAG..."
    python3 tools/release/generate_ai_release_notes.py ${VERSION:+--version "$VERSION"} ${LAST_TAG:+--since "$LAST_TAG"} --output exports/release_notes_draft.txt

    echo ""
    echo "✅ Step 1 complete! Draft release notes saved to: exports/release_notes_draft.txt"
    echo ""
fi

# Step 2: Tagging and Pushing (Strictly requires 'develop' branch)
if [ "$RUN_STEP2" = true ]; then
    echo "=========================================="
    echo "🏷️  Step 2: Tagging & Publishing"
    echo "=========================================="

    # Ensure on develop branch
    BRANCH=$(git rev-parse --abbrev-ref HEAD)
    if [ "$BRANCH" != "develop" ]; then
        echo "❌ Error: You must be on the 'develop' branch to cut a release tag '$VERSION' (current branch: $BRANCH)."
        exit 1
    fi

    echo "🏷️  Tagging version $VERSION..."
    git tag -a "$VERSION" -m "Release $VERSION"
    if [ $? -ne 0 ]; then
        echo "❌ Error: Failed to create git tag '$VERSION'."
        exit 1
    fi

    echo "🚀 Pushing tag $VERSION to origin..."
    git push origin "$VERSION"
    if [ $? -ne 0 ]; then
        echo "❌ Error: Failed to push tag '$VERSION' to origin."
        exit 1
    fi

    echo "✅ Step 2 complete! Tag $VERSION pushed!"
else
    echo "ℹ️  Step 2 (Tagging) skipped."
    if [ -z "$VERSION" ]; then
        echo "   No version tag provided. To tag and push later (on 'develop' branch), run:"
        echo "   ./tools/release/prepare_release.sh <vX.Y.Z>"
    else
        echo "   To tag and push later (on 'develop' branch), run:"
        echo "   ./tools/release/prepare_release.sh $VERSION --step2"
    fi
fi

echo ""
echo "Next Steps:"
echo "1. Review draft release notes in exports/release_notes_draft.txt"
echo "2. Once published, run: ./tools/release/finish_release.sh"
