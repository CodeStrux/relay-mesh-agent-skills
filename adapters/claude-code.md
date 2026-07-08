# Adapter — Claude Code

**Install.** Claude Code's scanner looks one level deep under `~/.claude/skills/`, expecting `~/.claude/skills/<skill-name>/SKILL.md`. Symlink each skill dir in:

```bash
./install.sh                 # default target is ~/.claude/skills/
```

Symlinks point at the checkout, so `git pull` updates skills in place; re-run after add/rename/remove (it prunes dangling links). A skill loads on demand by its `description`; invoke the operator as `/relay-mesh`.

**Local notes file:** `CLAUDE.md`. Put your runner hostnames, users, and key paths there — never in a skill.

**Relay home:** `~/.claude/relay/<from>__<to>/`. The `relay-to-sibling` skill's `~/.agents/` examples map to `~/.claude/` for Claude Code (the skill says so at the top).

**Frontmatter:** Claude reads `name` + `description` — exactly what these skills carry.
