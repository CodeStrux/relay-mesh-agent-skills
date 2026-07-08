---
name: relay-mesh-roster
description: Use when authoring or growing a relay-mesh execute roster — rounds/rNNN/roster.json — before the roster gate (#2): choosing how many workers per domain, sharding a domain (count>1), minting a new domain from a template, tuning per-domain effort, or picking model slots. Covers the roster schema, the models-lock (modelEnv is a slot name from the operator's .env allowlist, never an inline id), the seven lint hard-blocks that make gate #2 refuse an unsafe fleet, the default-roster behavior, and the fleet-table review ritual. Companion to the relay-mesh operator skill.
---

# relay-mesh roster — authoring the execute fleet

`rounds/rNNN/roster.json` is the **dynamic execute fleet**: per domain, how many workers, on which persona, which model slot, at what effort. You author (or grow) it **before** running `relay-mesh roster` (gate #2). Gate #2 lints it hard and pins `sha256(roster.json)`; the typed `approve` is the human's. You never write `roster.approval.json`, and you never name a model id — only a **slot**. The roster governs the **execute** stage only; recon already ran inside `plan`.

Write no roster and `roster` authors a **default** one: a single count-1 worker per `## Domain brief:` heading in `plan.md`, personas matched by area (fallback template otherwise) — byte-identical to the pre-roster behavior. You only hand-author a roster to **grow or tune** the fleet.

## Schema

```json
{
  "version": 1,
  "execute": [
    { "domain": "backend",  "template": "exec-backend",  "count": 3, "modelEnv": "BACKEND_MODEL",  "effort": "xhigh" },
    { "domain": "frontend", "template": "exec-frontend", "count": 1, "modelEnv": "FRONTEND_MODEL", "effort": "high"  },
    { "domain": "docs",     "template": "exec-frontend", "count": 1, "modelEnv": "FRONTEND_MODEL", "effort": "medium" }
  ]
}
```

| Field | Meaning | Rules |
|---|---|---|
| `version` | schema version | the literal `1` |
| `domain` | the area a set of workers owns | unique; needs a matching `## Domain brief: <domain>` in `plan.md`; not `/^w\d+$/` (reserved shard namespace) |
| `template` | executor **profile** supplying the persona | the `name` of a `role: executor` profile (e.g. `exec-backend`, `exec-frontend`, `exec-infra`) |
| `count` | workers in this domain | integer **1–16**; `>1` shards the domain into `planner__<domain>__w<i>` pairs, each with its own workspace |
| `modelEnv` | model **slot** name | from the allowlist; never an inline id (no `/`) |
| `effort` | reasoning effort | one of `low` `medium` `high` `xhigh` |

`version` and `execute` are the only top-level keys; **any stray key (e.g. an inline `model`) is a hard parse error** (the schema is strict).

## Growth patterns

- **Shard a domain** — bump `count` (e.g. `backend: 3`). The engine spawns `planner__backend__w1..w3`, each an independent worker + workspace under the one domain. Cost and closure fold back under that domain.
- **Mint a new domain** — add an entry whose `domain` is new (e.g. `docs`), pick a `template` persona to run it, and **add a `## Domain brief: <domain>` section to `plan.md`** (which re-arms gate #1). Gate #2 hard-blocks a rostered domain with no brief, so a minted domain can never silently produce zero work.
- **Tune effort per domain** — raise `xhigh` for the hard domain, drop to `low`/`medium` where a template's default is overkill. Effort is per-entry and independent of the profile default.
- **Repoint the model** — change `modelEnv` to a different declared **slot** (not an id). Which slug a slot resolves to is the operator's `.env`, never yours.

## The models-lock

`modelEnv` is a **slot name**, resolved only through the operator's `.env` (falling back to the built-in `MODEL_DEFAULTS`). The legal slot set = every profile's `modelEnv` ∪ the `MODEL_DEFAULTS` keys (`PLANNER_MODEL`, `RECON_CODE_MODEL`, `VISION_MODEL`, `BACKEND_MODEL`, `FRONTEND_MODEL`, `INFRA_MODEL`, `MONITOR_MODEL`). You choose **among** the operator's declared slots; you can never inject a model id. `doctor --models` validates each slot's slug live against OpenRouter.

## Gate #2 lint — the seven hard-blocks (any → exit 1)

`roster` refuses an unsafe fleet before anything spawns. It blocks on:

1. **duplicate domain** — a `domain` appears twice.
2. **reserved domain** — `domain` matches `/^w\d+$/` (the shard-suffix namespace).
3. **missing brief** — no `## Domain brief: <domain>` section in `plan.md`.
4. **unknown template** — `template` is not an executor profile's name.
5. **inline model id** — `modelEnv` contains `/` (a slug, not a slot).
6. **unknown slot** — `modelEnv` is not in the allowlist (declare it in `profiles.json`, `MODEL_DEFAULTS`, or `.env`).
7. **unresolvable slot** — a known slot that resolves to nothing (set it in `.env`).

The three-line error names the offending domain and the fix — fix `roster.json` (or the plan), re-run `roster`. Schema-level errors (bad JSON, wrong `version`, empty `execute`, `count` outside 1–16, bad `effort`, a stray key) block the same way. The engine re-checks these at spawn time too, so a bad roster can never spawn workers even if the lint were bypassed.

## The fleet-table review ritual (before you hand the gate to the human)

`roster` prints a table with the model **slots resolved from `.env`**. Before the human types `approve`, walk it once — `domain × count × template × slot→model × effort` — and ask:

- Is each domain's worker `count` justified by its size, or is a shard wasted?
- Does every rostered domain have a `## Domain brief:` in the plan?
- Is `effort` matched to difficulty (not `xhigh` across the board)?
- Do the resolved models match what the operator intends?

Then let the human run `roster`. The approval keystroke is theirs, never yours.
