#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$repo_root/tests/tmp/continue-plan"
db_path="$tmp_dir/state.sqlite"
default_output="$tmp_dir/default.txt"
fallback_output="$tmp_dir/fallback.txt"

rm -rf "$tmp_dir"
mkdir -p "$tmp_dir"
sqlite3 "$db_path" < "$repo_root/tests/fixtures/state.sqlite.sql"

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_ROOT="$repo_root" \
  "$repo_root/bin/codex-shared-history" continue --dry-run session-openai-1 >"$default_output"

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_ROOT="$repo_root" \
CODEX_SHARED_HISTORY_DISABLE_FORK=1 \
CODEX_SHARED_HISTORY_DISABLE_RESUME=1 \
  "$repo_root/bin/codex-shared-history" continue --dry-run session-openai-1 >"$fallback_output"

rg -q 'strategy: fork' "$default_output"
rg -q 'session-openai-1' "$default_output"
rg -q 'strategy: import' "$fallback_output"
