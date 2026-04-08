#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

rg -q '^## Installation$' "$repo_root/README.md"
rg -q '^## Manual verification$' "$repo_root/README.md"
rg -q '^## License$' "$repo_root/README.md"
rg -q '^description: Use when' "$repo_root/skill/codex-shared-history/SKILL.md"
rg -q 'continue' "$repo_root/skill/codex-shared-history/SKILL.md"
rg -q 'local transcript import' "$repo_root/skill/codex-shared-history/SKILL.md"
rg -q 'sidebar-merge' "$repo_root/README.md"
rg -q 'sidebar-rollback' "$repo_root/README.md"
rg -q 'Sidebar Merge Flow' "$repo_root/skill/codex-shared-history/SKILL.md"
