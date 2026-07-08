# AGENTS.md — for coding agents installing these skills

This repo is a **skill pack**, not code you import. If you are an interactive coding agent (Claude Code, codex, hermes, opencode), these skills teach you to operate the **relay-mesh** engine as its **advisor/operator** — you shape the plan and the roster and run the CLI; you never do the workers' inference (that is always OpenRouter, from the operator's `.env`).

**Start with [`skills/relay-mesh/SKILL.md`](skills/relay-mesh/SKILL.md)** — the operator loop and iron rules. Its companions: `relay-mesh-roster` (the execute fleet), `relay-mesh-readouts` (reading a run), `relay-to-sibling` (the filesystem-relay convention).

The normative contract lives with the engine, not here: read relay-mesh's [`docs/OPERATOR.md`](https://github.com/CodeStrux/relay-mesh/blob/main/docs/OPERATOR.md) (agent-facing) and [`docs/protocol.md`](https://github.com/CodeStrux/relay-mesh/blob/main/docs/protocol.md) (on-disk). This repo links it, never copies it — see [`docs/CONTRACT.md`](docs/CONTRACT.md).

**Install:** `./install.sh <skills-dir>` symlinks each `skills/*/` into your agent's skills dir. Per-agent specifics — install path, which local-notes file (`CLAUDE.md` vs `AGENTS.md`), which relay home (`~/.claude/` vs `~/.agents/`) — are in [`adapters/`](adapters/).

The 60-second operator version:

- Loop: `doctor → plan → approve (gate #1) → roster (gate #2) → execute → verify`. Re-run any command to resume — the filesystem is the whole state machine.
- You MAY author two files, each before its gate: `rounds/rNNN/plan.md` and `rounds/rNNN/roster.json` (the execute fleet: domains × counts × model **slots** × effort).
- You MUST NOT write `*.approval.json`, reports, closures, `workspace/**`, or `usage*`. Both gates are the human's keystroke; models come only from `.env` (the roster names slots, never ids).
- Worker inference is **OpenRouter-only**. You are the front-end, never a worker backend.
- Exit codes: `0` ok · `1` error · `2` awaiting a human (a gate) · `3` blocked (first-class, not a failure).
