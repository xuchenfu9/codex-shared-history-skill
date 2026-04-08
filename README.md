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
~/src/codex-shared-history-skill/bin/codex-shared-history sidebar-merge --cwd "$PWD"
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
- `sidebar-merge [--apply] [--json] [--cwd <path>]`: preview or apply a local provider rewrite so old-account threads appear in the current Codex Desktop sidebar
- `sidebar-rollback [--json] <manifest-path>`: restore the original providers from a prior `sidebar-merge` manifest

## Manual verification

Run these commands against your real local Codex store:

```bash
bin/codex-shared-history scan --json | jq '.[0]'
bin/codex-shared-history search switch
bin/codex-shared-history export <old-session-id>
bin/codex-shared-history continue <old-session-id>
bin/codex-shared-history sidebar-merge --cwd "$PWD"
bin/codex-shared-history sidebar-merge --apply --cwd "$PWD"
```

What to verify:

- sessions created under different accounts/providers appear in the same local search result set
- `continue` first tries `fork` or `resume`
- if direct continuation fails, Codex starts a new thread with a local transcript import prompt
- `sidebar-merge --apply` creates a backup directory plus manifest before rewriting any local thread metadata
- after restarting Codex Desktop, threads previously tagged with another provider appear in the current sidebar for that cwd

## Sidebar merge workflow

Codex Desktop filters `thread/list` by the active `model_provider`. Old threads can still exist locally and be readable by id, but they do not appear in the default sidebar when their provider tag does not match the current account.

`sidebar-merge` fixes that locally by:

1. reading the current `model_provider` from `~/.codex/config.toml`
2. finding non-archived threads stored under other providers
3. defaulting to a dry-run preview
4. on `--apply`, backing up `state_5.sqlite` and writing a rollback manifest
5. rewriting the selected `threads.model_provider` values to the current provider

Example:

```bash
bin/codex-shared-history sidebar-merge --cwd /Users/you/project
bin/codex-shared-history sidebar-merge --apply --cwd /Users/you/project
bin/codex-shared-history sidebar-rollback ~/.codex/shared-history-backups/sidebar-merge-<timestamp>/manifest.json
```

## Limitations

- This project unifies local Codex history. It does not rewrite Codex cloud account ownership.
- The fallback path is a local transcript import, not a server-side continuation.
- The current implementation expects Codex local state in `~/.codex`.
- `sidebar-merge` rewrites local thread metadata in `state_5.sqlite`; this is why it creates a backup and rollback manifest first.

## License

MIT. See `LICENSE`.
