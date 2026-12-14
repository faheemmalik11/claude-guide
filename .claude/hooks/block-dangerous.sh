#!/usr/bin/env bash
# PreToolUse hook on Bash: hard-blocks the handful of commands that are
# almost never the right call and cannot be undone afterward. Narrow on
# purpose, this is a last-resort net, not a general command firewall.
set -uo pipefail

INPUT="$(cat)"
COMMAND="$(printf '%s' "$INPUT" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)"
[ -n "$COMMAND" ] || exit 0

deny() {
  python3 -c '
import json, sys
print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": sys.argv[1]}}))
' "$1"
  exit 0
}

if printf '%s' "$COMMAND" | grep -qE '\brm\s+(-[a-zA-Z]*[rf][a-zA-Z]*[rf]?[a-zA-Z]*|--recursive|--force)' \
   && printf '%s' "$COMMAND" | grep -qE '(^|[[:space:]])(/|~|\$HOME)([[:space:]]|$)'; then
  deny "rm -rf on / or the home directory is blocked, this is almost always a mistake and cannot be undone."
fi

if printf '%s' "$COMMAND" | grep -qE 'git\s+push.*(--force\b|-f\b)' \
   && printf '%s' "$COMMAND" | grep -qE '\b(main|master)\b'; then
  deny "Force-pushing straight over main/master is blocked, it can destroy history other people rely on."
fi

exit 0
