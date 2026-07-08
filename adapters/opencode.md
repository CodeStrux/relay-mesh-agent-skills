# Adapter — opencode

opencode follows the same **`AGENTS.md`** convention as codex: a repo-root instructions file it auto-reads. Consume these skills by vendoring the `skills/*/` dirs into a project and pointing its `AGENTS.md` at `skills/relay-mesh/SKILL.md` (and its companions), or by referencing them from your global instructions.

**Local notes file:** `AGENTS.md`.

**Relay home:** `~/.agents/relay/<from>__<to>/`.

**Frontmatter:** `name` + `description` is sufficient.
