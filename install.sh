#!/usr/bin/env bash
# Symlink every skill (a dir under skills/ containing SKILL.md) into the target skills dir.
# Default target is Claude Code's local skills dir; pass a path for e.g. ~/.hermes/skills
# or ~/.agents/skills.
set -euo pipefail

dest="${1:-$HOME/.claude/skills}"
here="$(cd "$(dirname "$0")" && pwd -P)"

mkdir -p "$dest"
# prune dangling symlinks left by renamed/removed skills (portable: no -xtype on BSD find)
find "$dest" -maxdepth 1 -type l ! -exec test -e {} \; -delete

for d in "$here"/skills/*/; do
  [ -f "${d}SKILL.md" ] || continue
  name="$(basename "$d")"
  ln -sfn "${d%/}" "$dest/$name"
  echo "linked: $name -> $dest/$name"
done
