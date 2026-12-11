#!/usr/bin/env bash
# Generate the user-level skill directory (default ~/.agents/skills) from this
# registry: one symlink per plugins/<plugin>/skills/<skill>.
#
# Never clobbers entries it does not own. Anything that is a real directory or a
# symlink pointing outside this repo (dotfiles, other checkouts) is left alone
# and reported.
#
# Usage:
#   scripts/link-skills.sh              # link into ~/.agents/skills
#   scripts/link-skills.sh DIR          # link into DIR
#   scripts/link-skills.sh --dry-run    # show what would change
#   scripts/link-skills.sh --check      # exit 1 on duplicate skill names

set -euo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
TARGET="${SKILLS_TARGET:-$HOME/.agents/skills}"
DRY_RUN=0
CHECK_ONLY=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --check) CHECK_ONLY=1 ;;
    -h|--help) sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) TARGET="$arg" ;;
  esac
done

mapfile_compat() { while IFS= read -r line; do printf '%s\n' "$line"; done; }

# name<TAB>source-dir
list_skills() {
  local dir name
  for dir in "$REPO_ROOT"/plugins/*/skills/*/; do
    [ -f "${dir}SKILL.md" ] || continue
    name=$(basename "$dir")
    printf '%s\t%s\n' "$name" "${dir%/}"
  done
}

skills=$(list_skills)
[ -n "$skills" ] || { echo "no skills found under plugins/*/skills/" >&2; exit 1; }

# Duplicate names collide in the flat skill namespace every harness uses.
dupes=$(printf '%s\n' "$skills" | cut -f1 | sort | uniq -d)
if [ -n "$dupes" ]; then
  echo "duplicate skill names (rename before linking):" >&2
  printf '  %s\n' $dupes >&2
  exit 1
fi
if [ "$CHECK_ONLY" -eq 1 ]; then
  echo "ok: $(printf '%s\n' "$skills" | wc -l | tr -d ' ') skills, no duplicate names"
  exit 0
fi

mkdir -p "$TARGET"
linked=0; relinked=0; skipped=0; pruned=0

while IFS=$'\t' read -r name src; do
  dest="$TARGET/$name"
  if [ -L "$dest" ]; then
    current=$(readlink "$dest")
    case "$current" in
      "$REPO_ROOT"/*) [ "$current" = "$src" ] || { [ $DRY_RUN -eq 1 ] || ln -sfn "$src" "$dest"; relinked=$((relinked+1)); continue; } ;;
      *) echo "skip  $name (symlink owned elsewhere: $current)"; skipped=$((skipped+1)); continue ;;
    esac
    [ -f "$dest/SKILL.md" ] && continue
  elif [ -e "$dest" ]; then
    echo "skip  $name (exists, not a symlink we own)"; skipped=$((skipped+1)); continue
  fi
  [ $DRY_RUN -eq 1 ] || ln -sfn "$src" "$dest"
  linked=$((linked+1))
done <<< "$skills"

# Prune symlinks that point into this repo but no longer have a skill.
for entry in "$TARGET"/*; do
  [ -L "$entry" ] || continue
  current=$(readlink "$entry")
  case "$current" in
    "$REPO_ROOT"/*) [ -e "$entry" ] || { [ $DRY_RUN -eq 1 ] || rm -f "$entry"; pruned=$((pruned+1)); } ;;
  esac
done

printf 'target: %s\nlinked: %d  relinked: %d  pruned: %d  skipped: %d\n' \
  "$TARGET" "$linked" "$relinked" "$pruned" "$skipped"
[ $DRY_RUN -eq 1 ] && echo "(dry run: nothing written)"
