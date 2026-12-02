#!/bin/bash

# Finish Release Script
# Merges develop into main and pushes using the merge_branches utility.

echo "🚢 Finalizing release: Merging develop into main..."

./tools/release/merge_branches.sh develop main

if [ $? -eq 0 ]; then
    echo "✅ Release finalized. 'main' is now up to date with the latest release."
else
    echo "❌ Release finalization failed."
    exit 1
fi
