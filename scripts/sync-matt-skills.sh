#!/usr/bin/env bash
set -euo pipefail

CANON="${MATT_SKILLS_CANON:-$HOME/agent_tools/skills-fork}"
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

if [[ ! -f "$CANON/skills/productivity/handoff/SKILL.md" ]]; then
  echo "canonical skills not found: $CANON" >&2
  exit 1
fi

echo "canonical: $CANON"
for root in "${ROOTS[@]}"; do
  [[ -d "$root/skills" ]] || continue
  echo "sync -> $root/skills"
  rsync -a --delete "$CANON/skills/" "$root/skills/"
done

# Add missing Matt skills to the agent symlink farms; do not disturb non-Matt skills.
for d in "${AGENTS[@]}"; do
  [[ -d "$d" ]] || continue
  while IFS= read -r skill; do
    name="$(basename "$skill")"
    if [[ ! -e "$d/$name" && ! -L "$d/$name" ]]; then
      ln -s "$skill" "$d/$name"
      echo "link -> $d/$name"
    fi
  done < <(find "$CANON/skills" -name SKILL.md -printf '%h\n' | sort -u)
done

echo "done; run check-matt-skills.sh"
