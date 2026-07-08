#!/usr/bin/env bash
# sync-consumers.sh [--dry-run] <consumer-repo-dir> [<consumer-repo-dir> ...]
#
# Vendor the relay-mesh-family skills from this repo (the source of truth) into downstream
# skill-pack repos that keep a flat one-dir-per-skill layout at their root (e.g. claude-code-skills,
# hermes-skills). It copies only the four skills this repo owns; every other skill in the consumer
# repo is left untouched.
#
# It does NOT git-commit — review and commit in each consumer repo yourself. Because the skill
# bodies are agent-neutral (paths and local-notes filenames name every agent inline), this is a
# straight copy that reconciles any drift back to this canonical source.
#
# Pass consumer repo dirs as ARGUMENTS — never hardcode machine paths in this repo.
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd -P)"   # repo root (this file lives in scripts/)
src="$here/skills"
skills=(relay-mesh relay-mesh-roster relay-mesh-readouts relay-to-sibling)

dry=0
if [[ "${1:-}" == "--dry-run" ]]; then dry=1; shift; fi
(( $# >= 1 )) || { echo "usage: sync-consumers.sh [--dry-run] <consumer-repo-dir> [<consumer-repo-dir> ...]" >&2; exit 1; }

sync_one() {  # sync_one <src-dir> <dest-dir>
  if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete "$1"/ "$2"/
  else
    rm -rf "$2"; mkdir -p "$2"; cp -R "$1"/. "$2"/
  fi
}

for repo in "$@"; do
  [[ -d "$repo" ]] || { echo "sync: no such dir: $repo" >&2; exit 1; }
  echo "== $repo"
  for s in "${skills[@]}"; do
    from="$src/$s"; to="$repo/$s"
    [[ -d "$from" ]] || { echo "  ! missing source skill: $s" >&2; exit 1; }
    if (( dry )); then
      echo "  would sync: $s -> $to"
    else
      sync_one "$from" "$to"
      echo "  synced: $s -> $to"
    fi
  done
done

if (( dry )); then
  echo "(dry run — nothing written)"
else
  echo "done. Review 'git status' / 'git diff' in each consumer repo, then commit there."
fi
