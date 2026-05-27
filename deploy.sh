#!/usr/bin/env bash
# Deploy know-me skill to ~/.cursor/skills/know-me via symlink.
# Re-run safely; will refuse to overwrite a non-symlink target.

set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/skills/know-me"
DST="$HOME/.cursor/skills/know-me"

if [ ! -d "$SRC" ]; then
  echo "✗ source not found: $SRC" >&2
  exit 1
fi

mkdir -p "$HOME/.cursor/skills"

if [ -L "$DST" ]; then
  echo "↻ replacing existing symlink: $DST"
  rm "$DST"
elif [ -e "$DST" ]; then
  echo "✗ refuses to overwrite non-symlink at: $DST" >&2
  echo "  remove or back it up first." >&2
  exit 1
fi

ln -s "$SRC" "$DST"
echo "✓ linked $DST → $SRC"
echo ""
echo "next:"
echo "  1. add the snippet from README.md to ~/.cursor/AGENTS.md"
echo "  2. start a new Cursor chat; the skill will load automatically"
