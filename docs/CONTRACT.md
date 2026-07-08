# The normative contract

These skills describe **how to operate** relay-mesh. The **contract** — what the engine actually guarantees — lives with the engine and is versioned with it. When the two disagree, the engine wins; update the skills to match.

## Normative sources (linked, never copied)

- **[`docs/OPERATOR.md`](https://github.com/CodeStrux/relay-mesh/blob/main/docs/OPERATOR.md)** — the agent-facing contract: the loop, the two gates, what the advisor may/must-not write, the roster schema, machine reads, exit codes, iron rules.
- **[`docs/protocol.md`](https://github.com/CodeStrux/relay-mesh/blob/main/docs/protocol.md)** — the on-disk protocol (authoritative; *"this document is the contract. Code conforms to it, not the other way around"*): directory layout, report status block, closure arithmetic, approval integrity, exit codes.
- **[`AGENTS.md`](https://github.com/CodeStrux/relay-mesh/blob/main/AGENTS.md)** — the engine's own 60-second advisor pointer.

## Compatibility

These skills are written against:

| Artifact | Version |
|---|---|
| relay-mesh engine | `0.1.0` |
| on-disk protocol | `1` |
| `roster.json` / `profiles.json` schema | `version: 1` |

If the engine's `--help`, exit codes, roster schema, or `costs --by` dimensions drift from what these skills document, the engine is the source of truth. A CI parity check against `relay-mesh help` output is a planned follow-up (brief milestone M4).
