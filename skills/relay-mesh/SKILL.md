---
name: relay-mesh
description: Use when operating a relay-mesh parallel workstream — planning a goal, walking the two approval gates (plan, then roster), authoring/approving the execute roster (how many agents, which domains), executing domain agents, monitoring, verifying, or closing a run — locally or on a remote runner box over ssh. relay-mesh is the open-source orchestrator (github.com/CodeStrux/relay-mesh) that fans a goal out to profile agents on open-weight models via OpenRouter and coordinates them through a filesystem relay. Covers the command loop, exit-code semantics (blocked ≠ failure), resume-by-re-run, and the iron rule that both gates (and the model choice) belong to the human.
---

# relay-mesh operator

Drive a relay-mesh run. The orchestrator fans a goal out to **profiles** (model + domain of expertise + effort): four recon agents → a planner → a **plan approval gate (#1)** → a **roster gate (#2)** that sets the *dynamic* execute fleet (how many workers, in which domains — new ones minted on demand, several per domain) → those domain executors in parallel → a monitor roll-up → a verifier, looping fix rounds until the outcome matches the goal. You are the **advisor/operator**: you propose the plan and the roster and run the CLI; you never do the workers' inference (that is always OpenRouter, from `.env`). Full agent-agnostic contract: `docs/OPERATOR.md` in the engine repo.

**Companion skills:** `relay-mesh-roster` (author/grow the execute fleet before gate #2) · `relay-mesh-readouts` (read a run: verdicts, closures, usage, clearing blocked) · `relay-to-sibling` (the filesystem-relay convention the closures share).

## Mental model

**The filesystem under `RELAY_ROOT` (default `./relay`) is the entire state.** There is no daemon and no database. Every command derives its phase from disk, so *resume is just re-running the command* — a killed `execute` re-launches only the pairs without reports. Never hand-edit reports, closures, usage, or approval files. You may author exactly two files, each **before** its gate: `rounds/rNNN/plan.md` (gate #1) and `rounds/rNNN/roster.json` (gate #2). Editing either after its approval voids that approval, and `execute` re-hashes **both** and will demand a re-approve.

## The operator loop

```bash
relay-mesh doctor                       # ALWAYS first on a new box/root — env, key, prompts, model slugs
relay-mesh plan "<goal>" \
  --attach board.png --project ~/src/app   # recon ×4 → plan.md with per-domain briefs
relay-mesh approve                      # HUMAN GATE #1 (plan) — see iron rule below
relay-mesh roster                       # HUMAN GATE #2 (fleet) — review/approve roster.json, writes briefs
relay-mesh execute                      # parallel executors + monitor; --area <a> to split across machines
relay-mesh verify                       # verdict; unsatisfied → scaffolds the next round's fix plan
relay-mesh status | relay-mesh watch    # derived state / live fleet table (watch never writes)
relay-mesh costs --by domain            # spend from usage.ndjson (also --by profile|round|model|stage)
```

`relay-mesh run "<goal>"` chains the whole loop with both interactive gates; bare re-run resumes.

**The roster (gate #2)** is the dynamic execute fleet — per domain a `template` (persona), a worker `count` (`>1` shards the domain), a model **slot** (`modelEnv`, resolved via `.env`), and an `effort`. To grow it, author `rounds/rNNN/roster.json` *before* running `roster`; write none and `roster` authors a default (one worker per brief). It lints hard and demands a typed `approve`. You never set a model id — only slot names. **Authoring, growth patterns, the models-lock, and the lint rules: see the `relay-mesh-roster` skill.**

## Exit codes (read them, don't parse prose)

| Code | Meaning | Your move |
|---|---|---|
| 0 | success / terminal-good | proceed |
| 1 | error or misuse (incl. plan/roster edited after approval, roster lint block) | read the three-line error; it names the fix |
| 2 | awaiting a human (gate pending / partial) | surface to the user; do not force |
| 3 | **blocked outcomes present** | first-class, NOT a failure — read the blocked report, relay what's needed to unblock |

## Iron rules

1. **Both gates belong to the human, and so does the model choice.** Never pass `--yes` to `approve` or `roster` unless the user explicitly told you to approve. The right move at gate #1: read `rounds/rNNN/plan.md`, summarize the domain briefs and any blocked recon, let the user run `approve`. At gate #2: propose `roster.json` (domains × counts × slots × effort), show the fleet table, let the user run `roster`. You name model **slots**, never ids — models resolve only from `.env`.
2. **Blocked ≠ failed.** A `status: blocked` report is work held for operator clearance — surface what and why; never restyle it as an error or retry it blindly.
3. **Artifacts are quarantined.** Executors write proposed files to `rounds/rNNN/workspace/<area>/files/` — never a live repo. Adopt via `git diff --no-index <repo> <workspace>` and deliberate copying.
4. **Don't fight the state machine.** Wrong phase for a command → the error says what's next; `relay-mesh status` prints the next suggested command.
5. Model IDs live only in env (`.env`); the OpenRouter key is seeded from 1Password (`op read`) — never committed, never in argv.

## Reading a run

At a glance (interpretation and playbooks live in the `relay-mesh-readouts` skill):

- `relay-mesh status --json` — machine-readable phase + pairs + spend + both approval hashes.
- `rounds/rNNN/roster.json` — the current execute fleet (read it back to confirm what will spawn).
- `rounds/rNNN/verify/verdict.json` — `{satisfied, gaps[]}`; `verdict.md` has the rationale.
- Per-pair `closure.json` — deterministic `{briefs[], totals:{pct, blocked[]}}` (same format as the `relay-to-sibling` skill's `relay-close.sh`). A sharded domain has one pair (`planner__<area>__w<i>`) per worker.
- `rounds/rNNN/usage/<stage>.json` — per-domain token report at each stage boundary (recon|execute|verify).
- `rounds/rNNN/monitor/rollup.md` — the monitor's one narrative roll-up per round.

**Clearing an exit-3 blocked outcome** and cost analysis are covered in `relay-mesh-readouts`.

## Operating on a remote runner box

Runs deploy to any box as `git clone + npm ci + npm run build + .env` — conventionally at `~/relay-mesh`. Your own runner hostnames, users, and key paths belong in your local operator notes (`CLAUDE.md` for Claude Code, `AGENTS.md` for codex/hermes/opencode), never in this skill. Recipes and troubleshooting: `references/operating-notes.md`. The two things that bite:

- **nvm is interactive-only**: non-interactive ssh needs `export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh"` before any `node`/`npm`.
- Long phases (`execute`) should run detached on the remote (`nohup … &` or tmux) — then poll with `relay-mesh status` / `watch` from a second connection.
