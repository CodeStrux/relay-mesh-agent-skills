---
name: relay-mesh-readouts
description: Use when reading or acting on a relay-mesh run's state — interpreting status --json, verify/verdict.json (satisfied + gaps), per-pair closure.json (pct + blocked), per-domain usage/<stage>.json, and the monitor rollup — or when clearing a blocked (exit 3) outcome or analyzing spend with costs --by. The recon/verify playbooks for turning a run's machine-readable outputs into the next operator move. Companion to the relay-mesh operator skill.
---

# relay-mesh readouts — reading a run and acting on it

Every relay-mesh output is a **pure function of the filesystem** — read-only, safe any time, re-derived on each command. This skill is the interpretation layer: what each file means and the move it implies.

## The machine reads

- **`relay-mesh status --json`** — the full derived state: `phase`, `round`, `approval`, `rosterApproval`, `planSha256`, `rosterSha256`, per-pair `recon[]` / `exec[]` (each `{pair, area, hasBrief, hasReport, status}`), `verdict`, and rolled-up `usage`. Its exit code mirrors the phase: `3` if any pair is blocked, `0` when `done`/`idle`, else `2`. Prefer this over scraping prose.
- **`rounds/rNNN/verify/verdict.json`** — `{ satisfied, gaps: [{area, description}], generated }`. `satisfied:false` always carries at least one gap; each names the area and what's missing. `verdict.md` has the rationale. Unsatisfied → `verify` has already scaffolded the next round's fix plan, and the loop returns to gate #1.
- **Per-pair `rounds/rNNN/exec/<pair>/closure.json`** — deterministic `{ pair, briefs: [{area, status, steps_done, steps_total, pct, plan_ref}], totals: {pct, blocked[]} }`. `totals.blocked` lists the areas held for clearance. Byte-compatible with the `relay-to-sibling` skill's `relay-close.sh`. A sharded domain has one pair (`planner__<area>__w<i>`) per worker.
- **`rounds/rNNN/usage/<stage>.json`** — per-domain token report at each stage boundary (`recon` | `execute` | `verify`): `{ stage, round, byDomain: [{domain, agents, calls, in, out, total}], totals }`. Shards fold under their domain.
- **`rounds/rNNN/monitor/rollup.md`** — the monitor's one narrative roll-up per round (human-readable, not parsed).

## Clearing a blocked outcome (exit 3)

`blocked` is **first-class — work held for operator clearance, not a failure.** Never restyle it as an error, and never blindly retry it. To clear it:

1. **Find it.** `status --json` (or a pair's `closure.json` `totals.blocked[]`) points at the blocked pair; the reason is in that pair's report — `rounds/rNNN/exec/<pair>/*.report.md`.
2. **Read why.** The report names what the worker held — a missing decision, a risky action the gate withheld, an external dependency, a cross-repo question.
3. **Decide what unblocks it.** Usually a human call or a fact from a sibling repo (see the `relay-to-sibling` skill) — not more inference. Provide it: edit an input, answer the question, or adjust the plan for the next round.
4. **Re-run only the unfinished pairs.** Resume is **per-pair** — re-running `execute` re-launches only pairs without a parseable report, so cleared work is never redone. Then `verify`.

## Cost interpretation

```bash
relay-mesh costs --by domain               # spend folded by domain (shards + minted workers under one domain)
relay-mesh costs --by stage --round r002   # recon vs execute vs verify for one round
```

`--by` takes `profile | round | model | domain | stage`; `--round rNNN` filters to one round. The source is the append-only `usage.ndjson` (one line per LLM call: `{ts, round, profile, model, in, out, stage?, domain?}`). Use `--by domain` to find the expensive domain, `--by stage` to see whether recon or execute dominates, `--by model` to catch a slot pointed at a pricey slug.
