# Adapter — codex

Codex reads a repo-root **`AGENTS.md`** as its instructions file of record. There is no `~/.codex/skills` scanner today, so consume these skills one of two ways:

- **Vendor into a project:** copy or symlink the `skills/*/` dirs the project needs, and have the project's `AGENTS.md` point at `skills/relay-mesh/SKILL.md` (and its companions).
- **Reference globally:** add a short pointer in your global instructions to this repo's `skills/relay-mesh/SKILL.md`.

**Local notes file:** `AGENTS.md` — runner hostnames/users/paths live there, never in a skill.

**Relay home:** `~/.agents/relay/<from>__<to>/`.

**Frontmatter:** `name` + `description` is all these skills rely on.
