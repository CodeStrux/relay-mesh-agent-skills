# Relay conventions — full reference

> Paths use `~/.agents/` (the shared agent home); Claude Code substitutes `~/.claude/` throughout.

Two filesystem conventions are supported. `SKILL.md` covers the **default** (the per-pair relay dir). This file documents the **legacy** convention plus the **recon brief structure** and **report integration** that both share.

## Legacy convention (plans/briefs + reports + chat signal)

Used by existing projects (e.g. stratos-whatsapp) before the relay dir existed. Still fully supported.

```
~/.agents/plans/<project>/briefs/<area>-recon.md     ← brief, written by the main session
~/.agents/plans/<project>/reports/<area>-recon.md    ← report, written by the sibling
```

- `<project>` namespaces by repo/product; `<area>` is short + stable (`backend`, `frontend`, `infra`, `idp`). A single global project may use the flat `~/.agents/plans/{briefs,reports}/`.
- Execution briefs drop the `-recon` suffix (e.g. `<area>-<slice>.md`).
- **Done signal:** the sibling replies in chat with exactly `done → ~/.agents/plans/<project>/reports/<area>-recon.md`. The main session watches for it and Reads the file.

Difference from the relay dir: no per-pair directory, no `closure.json`, no status block — completion is a human-read chat line, not a script-parsable artifact. Pick the relay dir when you want deterministic closure; pick legacy when a project already uses it.

## Recon brief structure (both conventions)

Every recon brief contains:
1. **Title** — `# <Sibling> sibling — recon brief`.
2. **Scope** — absolute repo path + a one-line stack.
3. **Rules** — read-only; cite `file:line`; do NOT propose changes; under ~800 words.
4. **Report structure** — numbered headings the sibling uses verbatim (Entities, API surface, Ingest path, Extension points, Tests, Gaps — tune per area).
5. **Output location** — exact path (relay dir: `<area>.report.md`; legacy: `reports/<area>-recon.md`). Overwrite if present; create the dir if missing.
6. **When done** — relay dir: write the report led by its status block; legacy: reply `done → <path>`.

Cap each brief at ~800 words. If a sibling needs more, split into two briefs (e.g. `backend-entities`, `backend-ingest`).

## Execution briefs

Same file shape, but the brief names plan steps + boundaries instead of audit headings. The sibling builds in the repo it **owns**, verifies (build/lint/test), writes its report (with the status block in the relay dir), and **flags anything cross-repo back rather than crossing the boundary**.

## Integrating reports (main / planner session)

When all siblings are done, Read every report in one batched call. Then:
- Add a **Recon findings** section: 5–10 bullets of what the recon contradicts or refines.
- Replace guess-paths in the plan with the real reported paths (e.g. assumed `service/MessageService` → actual `service/ConversationService.java:330`).
- Replace stale open questions with ones the recon surfaced.

Reports stay on disk — reference them by path; don't paste them into the plan. For relay-dir pairs, run `scripts/relay-close.sh <relay-dir>` to roll the status blocks into `closure.json`, the pair's machine-readable closure record.
