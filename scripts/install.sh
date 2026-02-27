#!/bin/bash
# Install code-simplification skill globally for Copilot CLI
set -e

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TARGET_DIR="$HOME/.copilot/skills/code-simplification"

mkdir -p "$HOME/.copilot/skills"

if [ -L "$TARGET_DIR" ]; then
    rm "$TARGET_DIR"
elif [ -d "$TARGET_DIR" ]; then
    mv "$TARGET_DIR" "${TARGET_DIR}.bak.$(date +%s)"
fi

ln -s "$SKILL_DIR" "$TARGET_DIR"
echo "✅ Installed code-simplification skill"
echo "   Source: $SKILL_DIR"
echo "   Target: $TARGET_DIR"
