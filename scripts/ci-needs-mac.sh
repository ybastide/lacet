#!/bin/bash
# scripts/ci-needs-mac.sh <base>: prints false when the commits since <base> only change documents that neither the app
# nor its tests read, else true. The app shows the changelogs, LICENSE and THIRD_PARTY_NOTICES.md; a test reads specs.
set -euo pipefail

files=$(git diff --name-only --no-renames "$1" HEAD)
[ -n "$files" ] || { echo true; exit; }
while IFS= read -r file; do
  case "$file" in
    docs/i18n/changelog/*) echo true; exit ;;
    docs/* | .github/ISSUE_TEMPLATE/* | .github/pull_request_template.md) ;;
    AGENTS.md | CLAUDE.md | CODE_OF_CONDUCT.md | CONTRIBUTING.md | NOTICE | README.md | SECURITY.md | TRADEMARKS.md) ;;
    *) echo true; exit ;;
  esac
done <<<"$files"
echo false
