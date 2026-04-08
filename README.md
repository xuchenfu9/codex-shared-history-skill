# Codex Shared History

Unify local Codex session discovery across `cc switch` account changes and continue prior work under the currently active account.

This repository ships a Codex skill plus a helper CLI:

- `bin/codex-shared-history`
- `skill/codex-shared-history/SKILL.md`

The tool treats your local `~/.codex` store as the durable history pool. It does not claim to migrate Codex cloud history between accounts.

## Installation

Clone this repository anywhere on your machine, then either:

1. Copy `skill/codex-shared-history` into `~/.codex/skills/`
2. Or symlink it into `~/.codex/skills/` so updates stay tracked in git

The helper CLI can be run from the repo directly:

```bash
~/src/codex-shared-history-skill/bin/codex-shared-history scan --json
~/src/codex-shared-history-skill/bin/codex-shared-history search chess
~/src/codex-shared-history-skill/bin/codex-shared-history continue session-openai-1
```

Requirements:

- `codex`
- `sqlite3`
- `jq`

## Commands

- `scan [--json]`: read the local Codex thread index from `~/.codex/state_5.sqlite`
- `search <query>`: search across locally stored sessions regardless of the account used when they were created
- `export <session-id>`: print a compact transcript summary from the local JSONL transcript
- `continue <session-id-or-query>`: continue a prior thread under the currently active account by trying `codex fork`, then `codex resume`, then a local transcript import fallback

## Manual verification

Run these commands against your real local Codex store:

```bash
bin/codex-shared-history scan --json | jq '.[0]'
bin/codex-shared-history search switch
bin/codex-shared-history export <old-session-id>
bin/codex-shared-history continue <old-session-id>
```

What to verify:

- sessions created under different accounts/providers appear in the same local search result set
- `continue` first tries `fork` or `resume`
- if direct continuation fails, Codex starts a new thread with a local transcript import prompt

## Limitations

- This project unifies local Codex history. It does not rewrite Codex cloud account ownership.
- The fallback path is a local transcript import, not a server-side continuation.
- The current implementation expects Codex local state in `~/.codex`.

## License

MIT. See `LICENSE`.
