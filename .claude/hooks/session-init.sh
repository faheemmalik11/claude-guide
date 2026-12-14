#!/usr/bin/env bash
# SessionStart hook: injects this project's current state straight into
# context at launch, instead of relying on the session to remember to go
# read STATUS.md/DECISIONS.md/OPEN-ITEMS.md itself.
set -uo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
ROOT="$PROJECT_DIR/.dev"
[ -d "$ROOT/client" ] && ROOT="$ROOT/client"

CONTEXT=""
add() {
  local label="$1" file="$2"
  [ -f "$file" ] || return 0
  CONTEXT="${CONTEXT}## ${label}
$(cat "$file")

"
}

add "Current status" "$ROOT/STATUS.md"
add "Decisions index" "$ROOT/DECISIONS.md"
add "Open items index" "$ROOT/OPEN-ITEMS.md"

[ -n "$CONTEXT" ] || exit 0

python3 - "$CONTEXT" <<'PY'
import json, sys
print(json.dumps({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": sys.argv[1]}}))
PY
exit 0
