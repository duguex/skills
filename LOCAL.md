# Local Matt skills policy

Canonical source: `~/agent_tools/skills-fork`.

- Base: upstream `mattpocock/skills` at `f72828b` (2026-12-05).
- Intentional local changes:
  - `skills/productivity/handoff/SKILL.md` saves to `~/handoff/`.
  - `skills/engineering/improve-codebase-architecture/SKILL.md` and `skills/engineering/implement/SKILL.md`: enabled model invocation (removed `disable-model-invocation: true`) and added Autonomous / Coordinator (AFK) mode so coordinators can run discovery → implementation → verification end-to-end without blocking on interactive grilling.
  - `skills/engineering/tdd/SKILL.md`: added an Autonomous / Coordinator (AFK) seam rule so `implement` and coordinators derive test seams from `GLOSSARY.md`, the spec/ticket, and public module entrypoints instead of blocking on interactive seam confirmation.
- The old `backup/pre-unify-2026-12-05` tag marks the pre-unification state.

## Do not edit plugin caches as the source

The CodeBuddy, OMP and Zcode plugin caches are symlinks to this repo's `skills/`. Treat them as mirrors, not sources. If a plugin manager replaces a symlink with a real directory, run the sync script to restore it.
After an upstream/plugin update, run:

```bash
bash ~/agent_tools/skills-fork/scripts/sync-matt-skills.sh
bash ~/agent_tools/skills-fork/scripts/check-matt-skills.sh
```

The check fails if any known mirror drifts, if `handoff` no longer targets `~/handoff/`, or if
the agent symlink farms point elsewhere.

## Update canonical

1. `git fetch upstream`
2. `git merge upstream/main`
3. Resolve the handoff line so it still says `~/handoff/`
4. `bash scripts/sync-matt-skills.sh && bash scripts/check-matt-skills.sh`

## Known mirrors

- `~/.codebuddy/plugins/cache/mattpocock/mattpocock-skills/*`
- `~/.codebuddy/plugins/marketplaces/mattpocock`
- `~/.omp/plugins/cache/marketplaces/mattpocock`
- `~/.omp/plugins/cache/plugins/mattpocock___mattpocock-skills___*`
- `~/.zcode/cli/plugins/cache/claude-plugins-official/mattpocock-skills/*`
- `~/.agents/skills` and `~/.claude/skills` (symlink farms to this repo)
