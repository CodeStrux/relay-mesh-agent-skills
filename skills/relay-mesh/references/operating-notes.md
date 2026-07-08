# relay-mesh — remote operating notes

Machine-agnostic recipes for running relay-mesh on a shared runner box. Substitute your own
`<user>@<host>` (and ssh flags) throughout — personal hostnames, users, and key paths belong in
your local operator notes (`CLAUDE.md` for Claude Code, `AGENTS.md` for codex/hermes/opencode),
never in this shared skill.

## Remote command template

Non-interactive ssh does not load nvm; always prefix:

```bash
ssh <user>@<host> '
  export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh"
  cd ~/relay-mesh && node dist/cli.js status
'
```

For a long phase, detach it and watch separately:

```bash
# terminal 1 — fire and detach
ssh <user>@<host> 'export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh"; cd ~/relay-mesh &&
  nohup node dist/cli.js execute > execute.log 2>&1 & echo "pid $!"'
# terminal 2 — observe (read-only, safe anytime)
ssh <user>@<host> '… ; cd ~/relay-mesh && node dist/cli.js status'
```

Exit codes survive ssh — `ssh <host> 'relay-mesh status'; echo $?` reads 0/1/2/3 as documented.
When piping output (`| head`), remember `$?` is the pipe's last command, not relay-mesh.

## First-time setup on a runner box (Fedora)

```bash
sudo dnf install -y git        # node via nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash
export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh" && nvm install 24
git clone https://github.com/CodeStrux/relay-mesh.git ~/relay-mesh
cd ~/relay-mesh && npm ci && npm run build
cp .env.example .env
# Seed the key from 1Password ON YOUR WORKSTATION, then paste into .env on the box:
op read -n 'op://<vault>/<openrouter-item>/api-key'
node dist/cli.js doctor          # exits 0 only when everything (incl. model slugs) checks out
```

## Splitting one round across machines

The relay root can be shared (syncthing/NFS) — the protocol's single-writer + atomic-rename rules
make this safe. Split executors by area:

```bash
# runner A                            # runner B
relay-mesh execute --area backend     relay-mesh execute --area frontend --area infra
```

Any machine can then run `verify` once `status` shows all exec pairs terminal.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `doctor` FAILs a model slug | slug drift on OpenRouter — take the "did you mean" suggestion into `.env` |
| `status` shows phase `awaiting-roster` | gate #2 is pending — review `rounds/rNNN/roster.json` (the execute fleet), then run `relay-mesh roster` |
| `roster` exits 1 with a lint list | the roster is unsafe (unknown template, inline model id, unknown slot, missing brief, reserved/duplicate domain) — fix `roster.json` (or the plan), re-run `roster` |
| `execute` exits 1: "plan/roster edited after approval" | expected integrity stop — `execute` re-hashes BOTH gates; re-run `approve` and/or `roster`, then `execute` |
| exit 3 anywhere | a `blocked` report — read it (`rounds/rNNN/exec/*/…report.md`), clear the blocker, re-run |
| phase seems stuck | `relay-mesh status` names the next command; state is pure filesystem — nothing is "running" between commands except a live `execute`/`run` |
| `node: command not found` over ssh | nvm not sourced — use the template above |
| tests/build fail on a fresh clone | stale checkout — `git pull --ff-only`; the repo must build clean from clone |
