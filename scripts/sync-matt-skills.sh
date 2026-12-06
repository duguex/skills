#!/usr/bin/env bash
set -euo pipefail

CANON="${MATT_SKILLS_CANON:-$HOME/agent_tools/skills-fork}"
CANON_SKILLS="$CANON/skills"
AGENTS=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
)
shopt -s nullglob
ROOTS=(
  "$HOME"/.codebuddy/plugins/cache/mattpocock/mattpocock-skills/*
  "$HOME"/.codebuddy/plugins/marketplaces/mattpocock
  "$HOME"/.omp/plugins/cache/marketplaces/mattpocock
  "$HOME"/.omp/plugins/cache/plugins/mattpocock___mattpocock-skills___*
  "$HOME"/.zcode/cli/plugins/cache/claude-plugins-official/mattpocock-skills/*
)

[[ -d "$CANON_SKILLS" ]] || { echo "canonical skills missing: $CANON_SKILLS" >&2; exit 1; }
BACKUP="${MATT_SKILLS_BACKUP:-/tmp/matt-skills-mirror-backup-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$BACKUP"

echo "canonical: $CANON"
for root in "${ROOTS[@]}"; do
  [[ -d "$root" ]] || continue
  target="$root/skills"
  if [[ -L "$target" ]]; then
    current="$(readlink -f "$target" || true)"
    if [[ "$current" == "$CANON_SKILLS" ]]; then
      echo "ok (symlink) $target"
      continue
    fi
    echo "replace symlink $target -> $current"
    rm -f "$target"
  elif [[ -e "$target" ]]; then
    dest="$BACKUP/$(printf '%s' "$root" | tr '/' '_')-skills"
    echo "backup $target -> $dest"
    mv "$target" "$dest"
  fi
  ln -s "$CANON_SKILLS" "$target"
  echo "link $target -> $CANON_SKILLS"
done

# Keep the agent symlink farms pointed at the canonical skill directories.
for d in "${AGENTS[@]}"; do
  [[ -d "$d" ]] || continue
  while IFS= read -r skill; do
    name="$(basename "$skill")"
    if [[ -L "$d/$name" ]]; then
      current="$(readlink -f "$d/$name" || true)"
      if [[ "$current" != "$skill" ]]; then
        ln -sfn "$skill" "$d/$name"
        echo "relink $d/$name -> $skill"
      fi
    elif [[ ! -e "$d/$name" ]]; then
      ln -s "$skill" "$d/$name"
      echo "link $d/$name -> $skill"
    fi
  done < <(find "$CANON_SKILLS" -name SKILL.md -printf '%h\n' | sort -u)
done

echo "done; backup: $BACKUP"
