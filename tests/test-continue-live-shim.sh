#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$repo_root/tests/tmp/continue-live"
db_path="$tmp_dir/state.sqlite"
shim_dir="$tmp_dir/bin"
shim_path="$shim_dir/codex"
fork_log="$tmp_dir/fork.log"
import_log="$tmp_dir/import.log"

rm -rf "$tmp_dir"
mkdir -p "$tmp_dir" "$shim_dir"
sqlite3 "$db_path" < "$repo_root/tests/fixtures/state.sqlite.sql"

cat >"$shim_path" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
log_path="${CODEX_SHARED_HISTORY_SHIM_LOG:?}"
printf '%s\n' "$*" >>"$log_path"
if [ "${1:-}" = "fork" ] && [ -n "${CODEX_SHARED_HISTORY_SHIM_FAIL_FORK:-}" ]; then
  exit 1
fi
if [ "${1:-}" = "resume" ] && [ -n "${CODEX_SHARED_HISTORY_SHIM_FAIL_RESUME:-}" ]; then
  exit 1
fi
exit 0
EOF
chmod +x "$shim_path"

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_ROOT="$repo_root" \
CODEX_SHARED_HISTORY_CODEX_BIN="$shim_path" \
CODEX_SHARED_HISTORY_SHIM_LOG="$fork_log" \
  "$repo_root/bin/codex-shared-history" continue session-openai-1 >/dev/null

CODEX_SHARED_HISTORY_DB="$db_path" \
CODEX_SHARED_HISTORY_ROOT="$repo_root" \
CODEX_SHARED_HISTORY_CODEX_BIN="$shim_path" \
CODEX_SHARED_HISTORY_SHIM_LOG="$import_log" \
CODEX_SHARED_HISTORY_SHIM_FAIL_FORK=1 \
CODEX_SHARED_HISTORY_DISABLE_RESUME=1 \
  "$repo_root/bin/codex-shared-history" continue session-openai-1 >/dev/null

rg -q '^fork session-openai-1$' "$fork_log"
rg -q '^fork session-openai-1$' "$import_log"
rg -q 'session-openai-1' "$import_log"
rg -q 'continue local Codex work after an account switch' "$import_log"
