---
name: codex-shared-history
description: Use when Codex account or profile switches make old threads hard to find, and you need to search local session history or continue a prior thread under the currently active account.
---

# Codex Shared History

## Overview

This skill treats local Codex transcripts as the durable history pool across `cc switch` or account changes. It helps find older sessions from any prior account state and continue them under the account that is active now.

This is local-history recovery. It is not a cloud account migration tool.

## When to Use

Use this skill when:

- Codex history looks different after switching accounts or profiles
- an older thread still exists locally but is awkward to reopen from the current account
- you want a stable way to search and continue prior work without depending on Codex cloud history ownership

Do not use this skill when:

- you need a true server-side migration between Codex accounts
- the local `~/.codex` store is missing

## Commands

Assume the helper repository lives at `~/src/codex-shared-history-skill`:

```bash
~/src/codex-shared-history-skill/bin/codex-shared-history search switch
~/src/codex-shared-history-skill/bin/codex-shared-history export <session-id>
~/src/codex-shared-history-skill/bin/codex-shared-history continue <session-id-or-query>
~/src/codex-shared-history-skill/bin/codex-shared-history sidebar-merge --cwd "$PWD"
```

## Continue Flow

The helper uses this order:

1. `codex fork <session-id>`
2. `codex resume <session-id>`
3. local transcript import into a fresh thread

The third path is explicit local transcript import. It rehydrates context from the local JSONL transcript and asks the current Codex account to continue from that imported context.

## Sidebar Merge Flow

Use this when old threads can still be read by id but do not appear in the current Codex Desktop sidebar after an account switch.

The helper uses this order:

1. `sidebar-merge` without `--apply` to preview which threads would be re-tagged
2. `sidebar-merge --apply` to rewrite local `threads.model_provider` values to the current provider
3. restart Codex Desktop so the sidebar reloads the merged local thread pool
4. `sidebar-rollback <manifest-path>` if you need to restore the old provider tags

This is a local visibility repair. It does not change cloud ownership of any Codex conversation.

## Common Mistakes

- Expecting the tool to rewrite Codex cloud history ownership
- Running it before `codex`, `sqlite3`, or `jq` are installed
- Forgetting that the imported fallback creates a new thread rather than reviving the original cloud thread
- Running `sidebar-merge --apply` without checking the dry-run preview first
