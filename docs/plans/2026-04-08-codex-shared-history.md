# Codex Shared History Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a standalone Codex skill and helper CLI that unify local Codex history across `cc switch` account changes and continue old work under the current account.

**Architecture:** Query Codex's local `state_5.sqlite` plus session JSONL transcripts, expose a small CLI for scan/search/continue/export, and wrap it in a skill that teaches Codex how to use the tool after account switches. Continue operations prefer `codex fork`, then `codex resume`, then transcript-based reconstruction. For users who want old-account threads back in the Codex Desktop sidebar, add a reversible local metadata rewrite that normalizes `threads.model_provider` to the current provider.

**Tech Stack:** POSIX shell, `sqlite3`, `jq`, Codex CLI, Markdown skill docs

---

### Task 1: Scaffold repository metadata

**Files:**
- Create: `README.md`
- Create: `LICENSE`
- Create: `.gitignore`

**Step 1: Write the failing test**

Create a simple smoke script target expectation in the README that references the future CLI entrypoint `bin/codex-shared-history`.

**Step 2: Run test to verify it fails**

Run: `test -x bin/codex-shared-history`
Expected: FAIL because the CLI does not exist yet.

**Step 3: Write minimal implementation**

Add repository metadata files and document the intended command names.

**Step 4: Run test to verify it still fails for the right reason**

Run: `test -x bin/codex-shared-history`
Expected: FAIL because metadata exists but the executable is still missing.

### Task 2: Add fixture-based test harness

**Files:**
- Create: `tests/fixtures/state.sqlite.sql`
- Create: `tests/fixtures/session-a.jsonl`
- Create: `tests/fixtures/session-b.jsonl`
- Create: `tests/test-search.sh`

**Step 1: Write the failing test**

`tests/test-search.sh` should:

- build a temporary SQLite DB from `tests/fixtures/state.sqlite.sql`
- point the CLI at fixture paths
- assert that searching for a known keyword returns the expected session id

**Step 2: Run test to verify it fails**

Run: `bash tests/test-search.sh`
Expected: FAIL because `bin/codex-shared-history` is missing.

**Step 3: Write minimal implementation**

Add the fixture files and the test script only.

**Step 4: Run test to verify it fails cleanly**

Run: `bash tests/test-search.sh`
Expected: FAIL with a missing executable error.

### Task 3: Implement `scan` and `search`

**Files:**
- Create: `bin/codex-shared-history`
- Modify: `tests/test-search.sh`

**Step 1: Write the failing test**

Extend `tests/test-search.sh` to assert:

- `scan --json` emits both fixture sessions
- `search chess` returns the chess-related fixture row

**Step 2: Run test to verify it fails**

Run: `bash tests/test-search.sh`
Expected: FAIL because the CLI does not implement `scan` and `search`.

**Step 3: Write minimal implementation**

Implement:

- argument parsing for `scan` and `search`
- SQLite query for thread rows
- JSON output mode
- substring/fuzzy scoring good enough for fixture expectations

**Step 4: Run test to verify it passes**

Run: `bash tests/test-search.sh`
Expected: PASS

### Task 4: Add transcript export support

**Files:**
- Create: `tests/test-export.sh`
- Modify: `bin/codex-shared-history`

**Step 1: Write the failing test**

`tests/test-export.sh` should assert that:

- `export <session-id>` reads the matching JSONL transcript
- exported summary includes the first user message and at least one assistant reply

**Step 2: Run test to verify it fails**

Run: `bash tests/test-export.sh`
Expected: FAIL because `export` is not implemented.

**Step 3: Write minimal implementation**

Add:

- session-id lookup
- transcript JSONL parsing via `jq`
- compact summary rendering

**Step 4: Run test to verify it passes**

Run: `bash tests/test-export.sh`
Expected: PASS

### Task 5: Add continue strategy resolution

**Files:**
- Create: `tests/test-continue-plan.sh`
- Modify: `bin/codex-shared-history`

**Step 1: Write the failing test**

`tests/test-continue-plan.sh` should assert that `continue --dry-run <session-id>` reports:

- `fork` as the primary strategy when `codex` is present
- transcript import fallback when fork/resume are disabled in test mode

**Step 2: Run test to verify it fails**

Run: `bash tests/test-continue-plan.sh`
Expected: FAIL because `continue` is not implemented.

**Step 3: Write minimal implementation**

Implement:

- target resolution by id or search query
- `--dry-run`
- ordered strategy reporting: `fork`, `resume`, `import`

**Step 4: Run test to verify it passes**

Run: `bash tests/test-continue-plan.sh`
Expected: PASS

### Task 6: Implement live continue execution

**Files:**
- Modify: `bin/codex-shared-history`
- Create: `tests/test-continue-live-shim.sh`

**Step 1: Write the failing test**

Use a shim `codex` executable in `PATH` to assert:

- the CLI invokes `codex fork <session-id>` first
- it falls back to transcript import invocation when the shim returns failure

**Step 2: Run test to verify it fails**

Run: `bash tests/test-continue-live-shim.sh`
Expected: FAIL because the command execution path is missing.

**Step 3: Write minimal implementation**

Add:

- `continue` live execution
- controlled fallback behavior
- explicit messages about what happened

**Step 4: Run test to verify it passes**

Run: `bash tests/test-continue-live-shim.sh`
Expected: PASS

### Task 7: Write the skill package

**Files:**
- Create: `skill/codex-shared-history/SKILL.md`
- Modify: `README.md`

**Step 1: Write the failing test**

Create a checklist in a smoke script that asserts the skill doc contains:

- a `Use when...` description
- command examples for `search` and `continue`
- a limitation note about local-only history unification

**Step 2: Run test to verify it fails**

Run: `rg -n "Use when|continue|local-only" skill/codex-shared-history/SKILL.md`
Expected: FAIL because the skill file does not exist yet.

**Step 3: Write minimal implementation**

Author the skill to:

- explain triggers
- describe the local-history trust model
- show the helper command workflow
- avoid claiming cloud account migration

**Step 4: Run test to verify it passes**

Run: `rg -n "Use when|continue|local-only" skill/codex-shared-history/SKILL.md`
Expected: PASS

### Task 8: Verify end-to-end locally

**Files:**
- Modify: `README.md`

**Step 1: Write the failing test**

Document an end-to-end manual verification checklist in the README before running it.

**Step 2: Run test to verify it fails**

Run: `rg -n "Manual verification" README.md`
Expected: FAIL until the section is added.

**Step 3: Write minimal implementation**

Add:

- setup requirements
- local verification steps against `~/.codex`
- sample commands

**Step 4: Run tests to verify it passes**

Run:

- `bash tests/test-search.sh`
- `bash tests/test-export.sh`
- `bash tests/test-continue-plan.sh`
- `bash tests/test-continue-live-shim.sh`

Expected: PASS

### Task 9: Prepare GitHub sharing

### Task 10: Add reversible sidebar merge support

**Files:**
- Modify: `bin/codex-shared-history`
- Create: `tests/test-sidebar-merge.sh`
- Modify: `README.md`
- Modify: `skill/codex-shared-history/SKILL.md`

**Step 1: Write the failing test**

`tests/test-sidebar-merge.sh` should assert that:

- `sidebar-merge --json` previews old-provider threads without modifying the SQLite DB
- `sidebar-merge --apply --json` rewrites matching `threads.model_provider` rows to the current provider
- `sidebar-rollback --json <manifest>` restores the original providers from the manifest

**Step 2: Run test to verify it fails**

Run: `bash tests/test-sidebar-merge.sh`
Expected: FAIL because the sidebar merge commands do not exist yet.

**Step 3: Write minimal implementation**

Add:

- current-provider detection from `config.toml`
- dry-run preview output
- automatic backup directory + manifest generation on apply
- rollback command that restores providers from the manifest

**Step 4: Run tests to verify it passes**

Run:

- `bash tests/test-sidebar-merge.sh`
- `bash tests/test-docs.sh`

Expected: PASS

**Files:**
- Modify: `README.md`
- Modify: `.gitignore`

**Step 1: Write the failing test**

Add README expectations for:

- install instructions
- skill installation path
- license section

**Step 2: Run test to verify it fails**

Run: `rg -n "Installation|License|skill" README.md`
Expected: FAIL until the final sharing copy is present.

**Step 3: Write minimal implementation**

Finalize docs for public sharing and ensure no personal machine data is committed.

**Step 4: Run test to verify it passes**

Run: `rg -n "Installation|License|skill" README.md`
Expected: PASS

Plan complete and saved to `docs/plans/2026-04-08-codex-shared-history.md`. Two execution options:

**1. Subagent-Driven (this session)** - I dispatch fresh subagent per task, review between tasks, fast iteration

**2. Parallel Session (separate)** - Open new session with executing-plans, batch execution with checkpoints

**Which approach?**
