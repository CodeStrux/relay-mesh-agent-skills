# relay-mesh-agent-skills

An open-source, agent-agnostic **skill pack** that teaches any interactive coding agent — Claude Code, codex, hermes, opencode — to operate [relay-mesh](https://github.com/CodeStrux/relay-mesh) as an **advisor/operator**: plan a goal, walk the two human gates, author and grow the execute roster, drive the CLI, and read a run — **without ever performing worker inference itself** (that is always OpenRouter, from the operator's `.env`).

In the open [agentskills](https://agentskills.io) format: one directory per skill under `skills/`, each with a `SKILL.md` plus optional `references/` and `scripts/`. This repo is the **single source of truth**; relay-mesh's `docs/OPERATOR.md` + `docs/protocol.md` stay the normative contract, linked (see [`docs/CONTRACT.md`](docs/CONTRACT.md)), never copied.

## Installation

```bash
git clone git@github.com:CodeStrux/relay-mesh-agent-skills.git
cd relay-mesh-agent-skills
./install.sh                    # → ~/.claude/skills/   (Claude Code)
./install.sh ~/.hermes/skills   # → Hermes's local skills dir
./install.sh ~/.agents/skills   # → the shared agent skills dir
```

Symlinks point at the checkout, so `git pull` updates installed skills in place; re-run `install.sh` after skills are added, renamed, or removed (it prunes dangling links). Per-agent install and consumption details: [`adapters/`](adapters/).

## Skills

| Name | Purpose |
|------|---------|
| [`relay-mesh`](skills/relay-mesh/SKILL.md) | The operator centerpiece: the command loop (`doctor → plan → approve → roster → execute → verify`), exit-code semantics (blocked ≠ failure), resume-by-re-run, remote-runner recipes, and the iron rule that both gates and the model choice belong to the human. |
| [`relay-mesh-roster`](skills/relay-mesh-roster/SKILL.md) | Authoring/growing the execute fleet (`roster.json`) before gate #2: the schema, sharding and minting domains, per-domain effort, the models-lock (slots, never ids), and the seven lint hard-blocks. |
| [`relay-mesh-readouts`](skills/relay-mesh-readouts/SKILL.md) | Reading a run and acting on it: `status --json`, `verdict.json`, per-pair `closure.json`, per-domain `usage/<stage>.json`, clearing a blocked (exit 3) outcome, and cost analysis with `costs --by`. |
| [`relay-to-sibling`](skills/relay-to-sibling/SKILL.md) | The cross-session boundary protocol: relay a precise question, recon brief, or execution slice to a separate agent session that owns a sibling repo, through a filesystem relay with a deterministic `closure.json` — byte-compatible with relay-mesh's per-pair closures. |

## How they relate

`relay-mesh` is the entry point — the full advisor loop and iron rules. `relay-mesh-roster` and `relay-mesh-readouts` are the two depth skills it points into: one for the gate-#2 fleet, one for interpreting a run's outputs. `relay-to-sibling` is the companion filesystem-relay convention; relay-mesh's per-pair `closure.json` shares its byte-compatible format (`scripts/relay-close.sh`). Every skill is **worker-neutral**: the agent is a front-end, never a worker backend.

## Layout

```
skills/<skill-name>/SKILL.md   # + optional references/, scripts/
adapters/                      # how each front-end consumes the skills
docs/CONTRACT.md               # pinned pointer to the normative engine docs
install.sh                     # symlink skills/* into an agent's skills dir
scripts/sync-consumers.sh      # vendor skills/* into downstream skill-pack repos
```

## Conventions

- `SKILL.md` stays under ~135 lines; depth goes to `references/`, `scripts/`.
- Frontmatter is `name` + `description` only — the strict subset every front-end reads.
- **No personal machine data in skills** — hostnames, users, and key paths stay in each operator's local notes; skills use `<user>@<host>` placeholders.
- Both relay-mesh gates (and the model choice) are the human's; skills never author `*.approval.json` or a model id.
- Commits: single author, no co-author trailers.

## License

MIT — see [LICENSE](LICENSE).
