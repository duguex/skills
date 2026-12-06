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

fail=0
say_fail() { echo "FAIL: $*" >&2; fail=1; }

[[ -f "$CANON_SKILLS/productivity/handoff/SKILL.md" ]] || say_fail "canonical handoff missing"
grep -q '~/handoff/' "$CANON_SKILLS/productivity/handoff/SKILL.md" || say_fail "canonical handoff does not target ~/handoff/"
[[ -d "$CANON_SKILLS/in-progress/perfect-docs" ]] || say_fail "canonical missing perfect-docs"

for root in "${ROOTS[@]}"; do
  [[ -d "$root" ]] || continue
  target="$root/skills"
  if [[ ! -L "$target" ]]; then
    say_fail "not a symlink: $target"
    continue
  fi
  real="$(readlink -f "$target" || true)"
  [[ "$real" == "$CANON_SKILLS" ]] || say_fail "wrong symlink: $target -> $real"
done

for d in "${AGENTS[@]}"; do
  [[ -d "$d" ]] || continue
  while IFS= read -r skill; do
    name="$(basename "$skill")"
    if [[ ! -L "$d/$name" ]]; then
      say_fail "missing symlink: $d/$name"
      continue
    fi
    real="$(readlink -f "$d/$name" || true)"
    [[ "$real" == "$skill" ]] || say_fail "wrong symlink: $d/$name -> $real"
  done < <(find "$CANON_SKILLS" -name SKILL.md -printf '%h\n' | sort -u)
done

if git -C "$CANON" remote get-url upstream >/dev/null 2>&1; then
  git -C "$CANON" fetch -q upstream || true
  up="$(git -C "$CANON" rev-parse upstream/main 2>/dev/null || true)"
  head="$(git -C "$CANON" rev-parse HEAD)"
  if [[ -n "$up" ]] && ! git -C "$CANON" merge-base --is-ancestor "$up" "$head"; then
    echo "WARN: canonical HEAD is behind upstream/main ($up)" >&2
  fi
fi

if [[ "$fail" -eq 0 ]]; then
  echo "OK: Matt skills unified as symlinks; handoff targets ~/handoff/"
fi
exit "$fail"
