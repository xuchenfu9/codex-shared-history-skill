# Codex Shared History Design

## Goal

Make Codex conversations survivable across `cc switch` account changes by treating the local Codex session store as the source of truth. The solution should let the user search all local sessions and continue an old thread under the currently active account without relying on Codex cloud-side history migration.

## Problem Statement

`cc switch` changes the active Codex credentials and effectively changes which account the desktop app is using. The user experiences this as a split conversation pool: old windows stop being practical to reopen after a switch, and the active account appears to have a different history pool.

Local inspection shows that Codex already stores session metadata and transcripts in a shared local state directory:

- `~/.codex/state_5.sqlite`
- `~/.codex/session_index.jsonl`
- `~/.codex/sessions/**/*.jsonl`

This means the durable local history is not actually gone. The missing capability is a stable workflow that:

1. discovers sessions across prior account states,
2. searches them consistently,
3. resumes or forks them under the current account,
4. falls back to transcript-based context reconstruction when direct resume/fork is not enough.

## Non-Goals

- Do not claim to migrate or rewrite Codex cloud-side account history.
- Do not patch Codex Desktop internals or binary state.
- Do not modify `cc switch` internals.
- Do not alter the OpenClaw repo.

## User-Facing Outcome

The user gets a standalone Codex skill plus helper commands that provide:

- a unified local session index across account switches,
- searchable history by thread title, first user message, cwd, provider, and timestamp,
- a "continue this under my current account" flow,
- a transcript fallback that starts a new thread with a concise imported context summary,
- an optional sidebar merge flow that rewrites local provider tags so old-account threads appear in the current desktop sidebar.

## Approaches Considered

### 1. Patch Codex Desktop internals

Rejected. No source is available in this workspace, the risk is high, and the result would not be a portable shareable skill.

### 2. Copy cloud history from one account to another

Rejected as a primary design. There is no verified public migration/import path here, and pretending otherwise would be brittle and misleading.

### 3. Unify local history and continue under the current account

Chosen. Local transcripts are present and queryable. `codex resume` and `codex fork` already operate on local session ids. This gives a robust, shareable workflow with clear failure handling.

### 4. Normalize local provider tags for sidebar visibility

Chosen as an additional local-only workflow. Investigation against the live Codex app server showed that `thread/read` can still access old-provider threads, while the default `thread/list` response for the current workspace excludes them unless their `model_provider` matches the active account. Rewriting `threads.model_provider` locally is therefore enough to make those threads visible in the current sidebar. This must be guarded by automatic backups plus an explicit rollback manifest.

## Architecture

The repository will contain three layers:

### 1. Session Scanner

A local CLI helper reads Codex's local session state and produces a normalized index row per thread. Primary data comes from `state_5.sqlite`, with transcript details enriched from `sessions/**/*.jsonl` when needed.

Normalized fields:

- `id`
- `title`
- `first_user_message`
- `cwd`
- `model_provider`
- `model`
- `created_at`
- `updated_at`
- `rollout_path`

### 2. Continue Engine

The continue command accepts a session id or search match and tries strategies in order:

1. `codex fork <session-id>` under the current account
2. `codex resume <session-id>` when appropriate
3. transcript import fallback:
   - read the old local transcript
   - extract compact user/assistant context
   - launch a fresh Codex thread with an import prompt under the current account

The fallback explicitly tells the user that this is a local reconstruction, not a cloud-side continuation.

### 3. Codex Skill Wrapper

The skill documents when to use the tool, how to discover prior threads, and how to continue work safely after an account switch. The skill will call the helper CLI rather than embedding complex shell logic inline.

### 4. Sidebar Merge Engine

The helper adds a local metadata repair flow:

1. detect the current provider from `~/.codex/config.toml`
2. find local threads whose `model_provider` differs from the current provider
3. preview those candidates in dry-run mode
4. on apply:
   - back up `state_5.sqlite`
   - emit a manifest containing thread ids and original providers
   - rewrite the selected rows to the current provider
5. restore old providers with a rollback command if needed

## Command Surface

The helper CLI will expose:

- `scan`: refresh and print the local unified session index
- `search <query>`: fuzzy search unified history
- `continue <session-id-or-query>`: continue a selected thread under the current account
- `export <session-id>`: print a compact local transcript summary for debugging or manual reuse

## Data Flow

### Search Flow

1. Read rows from `~/.codex/state_5.sqlite`.
2. Normalize and score matches against query text.
3. Print concise results with session id, title, provider, updated time, and cwd.

### Continue Flow

1. Resolve the target session.
2. Verify local transcript and metadata exist.
3. Attempt `codex fork`.
4. If fork fails, attempt `codex resume`.
5. If resume/fork still fail, generate an import prompt from the transcript and start a new thread.

## Error Handling

- Missing `~/.codex` state: fail fast with a clear prerequisite message.
- Missing `sqlite3`, `jq`, or `codex`: fail fast with install guidance.
- Missing transcript file for a thread row: continue search operations but mark that row as "metadata only".
- No search matches: return a clear empty result without side effects.
- Fork/resume failure: show the exact fallback decision and use transcript import when possible.

## Testing Strategy

Use TDD for the helper CLI:

- fixture SQLite DB with sample `threads` rows from multiple providers
- fixture transcript JSONL files
- search ranking tests
- session resolution tests
- continue-strategy selection tests
- transcript compaction tests

The skill itself will be validated by:

- example invocations in the README
- a smoke test script that runs `scan` and `search` against fixtures
- manual verification against the live `~/.codex` store on this machine

## Packaging and Sharing

The repository will be standalone and GitHub-friendly:

- `README.md`
- `skill/codex-shared-history/SKILL.md`
- `bin/codex-shared-history`
- test fixtures and lightweight verification
- MIT license

The repo will explain the limitation clearly: it unifies and reuses local Codex history across account switches, but it does not rewrite Codex cloud account ownership.
