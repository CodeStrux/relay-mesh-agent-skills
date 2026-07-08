# Adapter — Hermes

**Install.** Hermes discovers skills from `~/.hermes/skills/` (local) and `~/.agents/skills/` (shared across agents):

```bash
./install.sh ~/.hermes/skills    # local
./install.sh ~/.agents/skills    # shared
```

Re-run after add/rename/remove; it prunes dangling links. Hermes loads a skill's `SKILL.md` on demand, no registration.

**Local notes file:** `AGENTS.md`.

**Relay home:** `~/.agents/relay/<from>__<to>/` — the canonical form the `relay-to-sibling` examples already use.

**Frontmatter:** Hermes accepts a richer superset (`version`, `author`, `license`, `platforms`, `metadata.hermes.{tags,related_skills}`), but the `name` + `description` subset these skills carry is valid and sufficient. Add the extra fields downstream only if you want them.
