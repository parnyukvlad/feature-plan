#!/usr/bin/env bash
# One-line installer for the feature-plan skill.
# Drops the skill into ~/.claude/skills/feature-plan/ (personal, all projects).
set -euo pipefail

DEST="${HOME}/.claude/skills/feature-plan"
RAW="https://raw.githubusercontent.com/parnyukvlad/feature-plan/main/plugins/feature-plan/skills/feature-plan/SKILL.md"

mkdir -p "$DEST"
curl -fsSL "$RAW" -o "$DEST/SKILL.md"

echo "✓ Installed feature-plan skill to $DEST"
echo
echo "This wrapper needs the gstack skills it composes:"
echo "  office-hours, grill-with-docs, autoplan (under ~/.claude/skills/)."
echo "Without them, phases 1 and 3 won't run."
