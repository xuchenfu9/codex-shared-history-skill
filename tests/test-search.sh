#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$repo_root/tests/tmp/search"
db_path="$tmp_dir/state.sqlite"

rm -rf "$tmp_dir"
mkdir -p "$tmp_dir"
sqlite3 "$db_path" < "$repo_root/tests/fixtures/state.sqlite.sql"

scan_json="$tmp_dir/scan.json"
search_output="$tmp_dir/search.txt"

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_ROOT="$repo_root" \
  "$repo_root/bin/codex-shared-history" scan --json >"$scan_json"

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_ROOT="$repo_root" \
  "$repo_root/bin/codex-shared-history" search chess >"$search_output"

jq -e 'length == 2' "$scan_json" >/dev/null
rg -q 'session-openai-1' "$search_output"
rg -q 'Switch Codex profile safely' "$search_output"
