#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$repo_root/tests/tmp/export"
db_path="$tmp_dir/state.sqlite"
output_path="$tmp_dir/export.txt"

rm -rf "$tmp_dir"
mkdir -p "$tmp_dir"
sqlite3 "$db_path" < "$repo_root/tests/fixtures/state.sqlite.sql"

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_ROOT="$repo_root" \
  "$repo_root/bin/codex-shared-history" export session-openai-1 >"$output_path"

rg -q 'session-openai-1' "$output_path"
rg -q 'How do I switch to the test Codex account without losing work\?' "$output_path"
rg -q 'Use a local session id and fork the thread under the active account\.' "$output_path"
