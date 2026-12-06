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

fail=0
say_fail() { echo "FAIL: $*" >&2; fail=1; }

[[ -f "$CANON/skills/productivity/handoff/SKILL.md" ]] || say_fail "canonical handoff missing"
grep -q '~/handoff/' "$CANON/skills/productivity/handoff/SKILL.md" || say_fail "canonical handoff does not target ~/handoff/"
[[ -d "$CANON/skills/in-progress/perfect-docs" ]] || say_fail "canonical missing perfect-docs"

for root in "${ROOTS[@]}"; do
  [[ -d "$root/skills" ]] || continue
  if ! diff -qr "$CANON/skills" "$root/skills" >/dev/null; then
    say_fail "drift: $root/skills"
  fi
  if ! grep -q '~/handoff/' "$root/skills/productivity/handoff/SKILL.md" 2>/dev/null; then
    say_fail "handoff target not ~/handoff/: $root"
  fi
done

for d in "${AGENTS[@]}"; do
  [[ -d "$d" ]] || continue
  if [[ ! -L "$d/handoff" ]]; then
    say_fail "missing symlink: $d/handoff"
  else
    target="$(readlink -f "$d/handoff")"
    [[ "$target" == "$CANON/skills/productivity/handoff" ]] || say_fail "wrong handoff symlink: $d -> $target"
  fi
  [[ -e "$d/perfect-docs" ]] || say_fail "missing perfect-docs in $d"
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
  echo "OK: Matt skills unified; handoff targets ~/handoff/"
fi
exit "$fail"
