#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$repo_root/tests/tmp/sidebar-merge"
db_path="$tmp_dir/state.sqlite"
config_path="$tmp_dir/config.toml"
backup_base="$tmp_dir/backups"

rm -rf "$tmp_dir"
mkdir -p "$tmp_dir"
sqlite3 "$db_path" < "$repo_root/tests/fixtures/state.sqlite.sql"

cat >"$config_path" <<'CONFIG'
model_provider = "crs"
CONFIG

dry_run_json="$tmp_dir/dry-run.json"
apply_json="$tmp_dir/apply.json"
rollback_json="$tmp_dir/rollback.json"

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_CONFIG="$config_path" \
CODEX_SHARED_HISTORY_BACKUP_BASE="$backup_base" \
  "$repo_root/bin/codex-shared-history" sidebar-merge --json --cwd /Users/demo/Developer/chess >"$dry_run_json"

jq -e '.mode == "dry-run"' "$dry_run_json" >/dev/null
jq -e '.current_provider == "crs"' "$dry_run_json" >/dev/null
jq -e '.candidate_count == 1' "$dry_run_json" >/dev/null
jq -e '.candidates[0].id == "session-openai-1"' "$dry_run_json" >/dev/null

before_provider="$(sqlite3 "$db_path" "select model_provider from threads where id = 'session-openai-1';")"
[ "$before_provider" = "OpenAI" ]

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_CONFIG="$config_path" \
CODEX_SHARED_HISTORY_BACKUP_BASE="$backup_base" \
  "$repo_root/bin/codex-shared-history" sidebar-merge --apply --json --cwd /Users/demo/Developer/chess >"$apply_json"

jq -e '.mode == "apply"' "$apply_json" >/dev/null
jq -e '.updated_count == 1' "$apply_json" >/dev/null
manifest_path="$(jq -r '.manifest_path' "$apply_json")"
[ -f "$manifest_path" ]

after_provider="$(sqlite3 "$db_path" "select model_provider from threads where id = 'session-openai-1';")"
[ "$after_provider" = "crs" ]

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_CONFIG="$config_path" \
CODEX_SHARED_HISTORY_BACKUP_BASE="$backup_base" \
  "$repo_root/bin/codex-shared-history" sidebar-rollback --json "$manifest_path" >"$rollback_json"

jq -e '.restored_count == 1' "$rollback_json" >/dev/null
restored_provider="$(sqlite3 "$db_path" "select model_provider from threads where id = 'session-openai-1';")"
[ "$restored_provider" = "OpenAI" ]
