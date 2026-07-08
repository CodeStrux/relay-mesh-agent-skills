# Relay worked examples

> Paths use `~/.agents/` (the shared agent home); Claude Code substitutes `~/.claude/` throughout.

## Ad-hoc (contract / IDP drift) — one round-trip

**Trigger (UI session):** sign-in returns `Invalid scopes: openid profile email stratos-org`. The FE sets `scope: 'openid profile email stratos-org'`.

**Bad relay:** *"Keycloak is rejecting our scopes, can you check the realm?"* — vague, 3+ round-trips.

**Good relay (sent verbatim):**
> Please relay to the backend session:
>
> Sign-in fails with literal error `Invalid scopes: openid profile email stratos-org` from `http://localhost:8080/realms/stratos/protocol/openid-connect/auth`. The FE requests `scope=openid profile email stratos-org` (set in `src/lib/auth-config.ts`).
>
> 1. Does the `stratos` realm define a client scope named `stratos-org`? (Expected: `deploy/keycloak/<realm>.json` → `clientScopes`.)
> 2. Is it assigned to `stratos-ui` as **Default** or **Optional**? Default scopes are emitted automatically and can't be requested via the OIDC `scope=` parameter — if so, dropping it from the FE string is the fix.
> 3. Exact case-sensitive name, and what claim does its mapper emit?
>
> Hypothesis: it's a default client scope, which is why the request-time `scope=` is rejected.

**Answer:** defined; assigned **default**; name `stratos-org`; emits `org_id`. Hypothesis confirmed. **Fix landed in the UI repo only** (drop `stratos-org` from `scope=`); the sibling was asked for facts, not a fix.

## Recon (multi-sibling audit before planning)

From a real Stratos session: the user wanted a 3-month product plan and said *"you won't be extracting the data — rely on sibling relay."*

- **Briefs:** `~/.agents/plans/stratos-whatsapp/briefs/{backend,frontend,infra}-recon.md`, each ~700 words, 8 numbered sections, file:line citations required.
- **Fired:** three persona'd siblings in parallel, each an agent session launched with its role profile and its brief as the opening prompt.
- **Reported:** each wrote its report and signaled completion (legacy: `done → …/reports/<area>-recon.md`; relay dir: report led by the status block, then `relay-close.sh`).
- **Integrated:** the main session Read all three in one batch, dropped a bet the recon proved impossible, folded discovered must-fixes into the right bets, replaced 10 guessed open questions with 9 grounded ones, swapped every guess-path for the real one.

Three Explore agents in the main session would have produced a similar audit but burned its context and left no durable artifact for next-day reference.
