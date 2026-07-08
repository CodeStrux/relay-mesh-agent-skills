---
name: relay-to-sibling
description: Use when working one slice of a multi-component system and the authoritative answer (or the execution) belongs to a sibling repo owned by a separate agent session — contract drift, realm/IDP config, DB/runtime shape vs generated types, a read-only recon before planning, or handing a sibling a plan slice to build. Symptoms — tempted to spelunk a repo you don't own, paper over a contract mismatch with a defensive guard, or guess at wire format. For work inside this session's own reach, prefer in-session subagents; relay only across true ownership boundaries. Default is a filesystem relay at ~/.agents/relay/<from>__<to>/ (~/.claude/relay/ for Claude Code): inbox brief, report, closure.json; the legacy plans/briefs+reports convention is also supported.
---

# relay-to-sibling

## Overview

In a multi-component project worked by **parallel agent sessions** (one per repo/area), each session owns its component and is a stranger to the rest. Don't spelunk across the boundary — compose a precise relay the sibling that *owns* the answer can act on. This skill defines **when to relay**, **what a relay contains**, and the **filesystem layout** that makes the round-trip one turn. The receiving session doesn't need this skill.

> **Paths:** examples below use `~/.agents/` (the shared agent home). **Claude Code substitutes `~/.claude/` for `~/.agents/` throughout.**

## Modes

| Mode | Use when | Shape |
|---|---|---|
| **Ad-hoc** | A specific question mid-task (contract mismatch, IDP error, drift). | Inline paste-ready block; sibling answers in chat. |
| **Recon** | Read-only audit of a sibling before planning. | File-based: brief → persona'd sibling → report. |
| **Execution** | Handing a sibling a plan slice to build in the repo it owns. | File-based: brief names steps + boundaries; sibling builds, reports. |

Ad-hoc is the default for a single question. Recon / Execution are file-based — reach for them when the work belongs to a repo another session owns (they keep this session's context lean and leave a durable artifact). Work within your own reach goes to in-session subagents instead.

## Relay directory (default)

File-based modes use a per-pair relay dir:
```
~/.agents/relay/<from>__<to>/
  <area>.brief.md     inbox item — the planner/main session writes it; the sibling reads it first
  <area>.report.md    the sibling writes it back, led by the status block below
  closure.json        emitted by scripts/relay-close.sh — never hand-written
```
`<from>__<to>` names the pair (e.g. `master-planner__backend`); `<area>` is short + stable (`backend`, `frontend`, `infra`). **Inbox awareness:** on launch a sibling lists its relay dir for un-reported `*.brief.md` before acting; the launch `@`-mention names the specific brief.

**Report status block** — every `<area>.report.md` opens with YAML so closure is deterministic, no AI:
```yaml
---
area: backend
status: complete        # complete | partial | blocked
steps_done: 5
steps_total: 5
plan_ref: ~/.agents/plans/<project>/poc-implementation-plan.md
---
```
Then `scripts/relay-close.sh ~/.agents/relay/<from>__<to>/` rolls every report into `closure.json` (per-area status + % + blockers) — the deterministic closure artifact for the pair. Under supervised autonomy, **`blocked`** is a first-class outcome — an action the risk gate held for operator clearance, not just an unfinished step; the sibling surfaces it and, if nothing independent remains, re-checks on a ~15-minute cadence.

The **legacy** convention (`~/.agents/plans/<project>/briefs|reports/` + a `done → <path>` chat signal, no relay dir) stays supported for existing projects — see `references/relay-conventions.md`.

## Sibling setup (persona'd sessions)

Each sibling is a **persona'd** agent session: a role-instruction file carrying its repo, this
protocol, and product constraints, loaded at launch so briefs stay lean. Any agent CLI that can
start with a profile/instruction file works — launch the session with the role active and hand it
the inbox brief as the opening prompt:
```bash
<agent-cli> --profile <role> "read and execute ~/.agents/relay/<from>__<to>/<area>.brief.md"
```
Siblings run under **supervised autonomy** — low-risk work proceeds unattended; genuinely risky
actions are held and surfaced (status `blocked`) rather than forced.

## Required content (ad-hoc relay)

1. **What broke, one line, the literal error** (verbatim, file:line).
2. **The exact endpoint / claim / config key** — HTTP method+path+operation id; auth realm+client+scope/claim; infra service name.
3. **What this session believes is true** (the generated type / documented schema + file path) — prose, not a consumer-code dump. This makes the question falsifiable.
4. **The facts you need back, numbered**, each with the command / path the sibling uses to answer it.
5. **A hypothesis**, marked as a guess — a thread for the sibling to pull.

## Iron rules

1. **Don't patch over a contract mismatch before you know the real shape** — a defensive guard that hides drift is worse than a crash; it masks the bug for everyone downstream.
2. **Don't read or modify the sibling repo from this session** — you'll race their edits and miss live state. Their *served* artifacts (OpenAPI doc, JSON Schema, health endpoint) are fair game — regenerate against those instead of asking, and drop that question.
3. **A relay is a question, not a task** — you ask for facts, you decide the fix locally. (Exception: an Execution brief to the sibling that *owns* the target repo.)
4. **One round-trip is the goal, and precision buys it** — exact endpoint + expected shape + a falsifiable hypothesis + numbered questions. The sibling has no effort dial you turn from here; the depth of its answer tracks the sharpness of your brief, not how hard you ask. While waiting, do reversible work that doesn't depend on the answer.

References: `references/relay-conventions.md` (legacy paths, recon brief structure, report integration) · `references/relay-examples.md` (worked ad-hoc + recon).
