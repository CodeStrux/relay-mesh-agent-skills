# Brief — `relay-mesh-agent-skills`

## Summary

An open-source, **agent-agnostic skill pack** that teaches any interactive coding agent
(Claude Code, codex, hermes, opencode) to operate [relay-mesh](https://github.com/CodeStrux/relay-mesh)
as an **advisor/operator**: plan a goal, walk the two human gates, author and grow the execute
roster, drive the CLI, and read a run's state — **without ever performing worker inference itself**
(that is always OpenRouter, from the operator's `.env`).

One canonical, versioned, community-consumable home for the operator knowledge that today is
duplicated across private, agent-specific repos.

## Why a separate repo

- **Kill the drift.** The operator skill currently exists as near-duplicate copies in
  `claude-code-skills` and `hermes-skills`; they already differ by hand-edited lines and will keep
  diverging. One source of truth removes that risk.
- **Separate the *contract* from the *skill*.** relay-mesh ships `docs/OPERATOR.md` + `AGENTS.md`
  as the **normative** contract, versioned with the engine. The *skill* (how an agent should think
  and act while driving it) is a different artifact with a different cadence — it belongs beside
  the agents, not the engine.
- **Shareable.** Open-sourcing the skills lets anyone drive relay-mesh with their own agent, and
  makes the multi-advisor design (claude/codex/hermes/opencode) real rather than aspirational.

## Positioning & boundaries

```
        relay-mesh (engine)                 relay-mesh-agent-skills (THIS repo)
   OpenRouter workers • filesystem      how an agent drives the engine as operator
   protocol • docs/OPERATOR.md  ◄──── normative contract linked, not copied ────►
              ▲                                        ▲
              │ driven via CLI + files                 │ consumed by
              └──────────────  advisor/operator agent  ┘
                          (Claude Code | codex | hermes | opencode)
```

- **In scope:** declarative Markdown skills + light reference docs describing *how to operate*.
- **Out of scope:** the engine, any inference/model config, secrets, machine-specific paths.
- Every skill is worker-neutral: the agent is a **front-end**, never a worker backend.

## Metadata

| Field | Value |
|---|---|
| name | `relay-mesh-agent-skills` |
| license | MIT (matches relay-mesh) |
| owner | CodeStrux (public) |
| topics | `relay-mesh` `agent-skills` `orchestration` `openrouter` `claude-code` `codex` `opencode` |

## Skills shipped (4)

### 1. `relay-mesh-operator` — the centerpiece

The full advisor loop and iron rules. (Port + promote the current `relay-mesh` SKILL.md to
canonical.)

- Loop: `doctor → plan → approve (gate #1) → roster (gate #2) → execute → verify`, resume-by-re-run.
- Iron rules: **both gates are the human's**; models resolve **only from `.env` slots**; workers
  are **OpenRouter-only**.
- Machine reads: `status --json`, `roster.json`, `verify/verdict.json`, per-pair `closure.json`,
  `usage/<stage>.json`.
- Exit-code literacy: `0/1/2/3`, with `blocked` (3) first-class, never restyled as failure.
- `references/operating-notes.md`: remote runner recipes, split-across-machines, troubleshooting.

### 2. `relay-mesh-roster` — roster authoring helper

A narrow skill for safely authoring/growing `rounds/rNNN/roster.json` before gate #2.

- The schema: `{version:1, execute:[{domain, template, count(1–16), modelEnv, effort}]}`.
- Growth patterns: **shard** a domain (`count>1` → `planner__<area>__w<i>` + per-shard workspace),
  **mint** a new domain (template + a matching `## Domain brief: <domain>` in the plan), tune
  effort per domain.
- The **models-lock**, explained: `modelEnv` is a slot **name** from the allowlist
  (`MODEL_DEFAULTS` keys ∪ profile `modelEnv`s), never an inline id; why `lintRoster` hard-blocks
  (unknown template/slot, inline id, missing brief, reserved/duplicate domain).
- The fleet-table review ritual (`domain × count × template × slot→model × effort`) before approval.

### 3. `relay-to-sibling` — companion filesystem-relay skill

The relay convention for a session acting as **one side** of a relay, byte-compatible with the
engine's `closure.json` / `relay-close.sh`. Ported from the existing `relay-to-sibling` skill and
kept in sync here so the pair (operator + sibling) lives in one place.

### 4. `relay-mesh-readouts` — recon/verify playbooks

Reading a run and acting on it.

- Interpret `verdict.json {satisfied, gaps[]}`, per-pair `closure.json {totals:{pct, blocked[]}}`,
  per-domain `usage/<stage>.json`.
- **Clearing blocked outcomes** (exit 3): locate the blocked report, decide what to relay to
  unblock, re-run only the unfinished pairs.
- Cost interpretation: `costs --by domain|stage [--round]`.

## Proposed layout

```
relay-mesh-agent-skills/
├── README.md                       # what this is, who it's for, install per agent
├── LICENSE                         # MIT
├── AGENTS.md                       # codex/opencode entry pointer (60-second version)
├── skills/
│   ├── relay-mesh-operator/
│   │   ├── SKILL.md
│   │   └── references/operating-notes.md
│   ├── relay-mesh-roster/SKILL.md
│   ├── relay-to-sibling/
│   │   ├── SKILL.md
│   │   └── scripts/relay-close.sh
│   └── relay-mesh-readouts/SKILL.md
├── adapters/                       # how each front-end consumes the skills
│   ├── claude-code.md              # symlink/copy skills/* into ~/.claude/skills
│   ├── codex.md                    # AGENTS.md convention
│   ├── hermes.md                   # hermes skill-pack convention
│   └── opencode.md
└── docs/
    └── CONTRACT.md                 # pinned link to relay-mesh docs/OPERATOR.md (the normative source)
```

## Format strategy (one source, many front-ends)

- **Canonical body = plain Markdown** (the SKILL.md body). The Claude `SKILL.md` frontmatter
  (`name` + `description`) is the superset manifest; other front-ends read the same body.
- **Native manifests are thin adapters, not forks.** Claude uses `SKILL.md` directly; codex/opencode
  point at `AGENTS.md`; hermes uses its pack format. Keep exactly one authoritative body per skill.
- The only per-agent variance we have today (a runner-note that says `CLAUDE.md` vs `AGENTS.md`) is
  handled by a one-line adapter note, never a divergent copy.

## Single source of truth & sync

- This repo is the **source**. `claude-code-skills` and `hermes-skills` become **thin consumers**
  (git submodule, vendor-and-pin, or a sync script) instead of maintaining their own copies.
- relay-mesh's `docs/OPERATOR.md` + `AGENTS.md` stay **normative**; skills link to a pinned version.
- Optional CI: assert each skill's documented command loop/flags still match `relay-mesh help`
  output (catches skill/engine drift automatically).

## Guardrails baked into every skill (non-negotiable)

1. Never author `*.approval.json` — both gates are the human's keystroke.
2. Never write reports, closures, `usage*`, or `workspace/**` — engine outputs.
3. Models only via `.env` slot names — never an inline id.
4. Workers are OpenRouter-only — the agent is a front-end, never a worker backend.
5. No secrets, hostnames, or machine paths committed — those live in the operator's local notes.

## Open decisions (need your call)

- **Consume vs. vendor:** do `claude-code-skills` / `hermes-skills` become submodules/consumers of
  this repo, or keep local copies synced by a script?
- **Skill naming:** `relay-mesh-operator` / `-roster` / `-readouts` (proposed) vs. keeping the flat
  `relay-mesh` name for the operator and nesting the rest.
- **relay-to-sibling:** fold it in here, or keep it as its own repo and just reference it?
- **Versioning:** tag skill releases against relay-mesh engine versions?

## Milestones

| # | Deliverable |
|---|---|
| M1 | `README` + `LICENSE` + `relay-mesh-operator` (ported from current SKILL.md) + `AGENTS.md` |
| M2 | `relay-mesh-roster` + `relay-mesh-readouts` |
| M3 | `relay-to-sibling` + `adapters/` + `docs/CONTRACT.md` |
| M4 (optional) | CI parity check vs `relay-mesh help` |
