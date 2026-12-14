#!/usr/bin/env bash
# PreToolUse hook scoped into a review-only subagent's own frontmatter `hooks:`
# block (removed automatically when that subagent finishes). The subagent is
# granted Bash for read-only inspection (git log/diff, test runners, grep,
# find); this denies anything that would let it write, so a reviewer cannot
# fix the thing it's supposed to be judging.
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

STRIPPED="$(printf '%s' "$COMMAND" | sed -E 's/[0-9]*>&[0-9]*//g; s/[0-9]*>>?[[:space:]]*\/dev\/null//g')"
if printf '%s' "$STRIPPED" | grep -qE '[0-9]*>>?[^&|]'; then
  deny "This agent reviews code, it doesn't write it. Redirecting output to a file is blocked, report the finding instead."
fi

if printf '%s' "$COMMAND" | grep -qE '\b(rm|mv|cp|touch|mkdir|chmod|chown|truncate|dd|tee)\b'; then
  deny "This agent reviews code, it doesn't write it. File-mutating commands are blocked, report the finding instead."
fi

if printf '%s' "$COMMAND" | grep -qE '\bgit\s+(commit|push|add|checkout|reset|stash|rm|mv|apply)\b'; then
  deny "This agent reviews code, it doesn't write it. Git commands that change the working tree or history are blocked."
fi

if printf '%s' "$COMMAND" | grep -qE '\b(npm|yarn|pnpm|bun)\s+(install|add|remove|uninstall|update)\b|\bpip3?\s+install\b'; then
  deny "This agent reviews code, it doesn't write it. Package installs are blocked."
fi

if printf '%s' "$COMMAND" | grep -qE '\bsed\b[^|]*-i\b'; then
  deny "This agent reviews code, it doesn't write it. In-place sed edits are blocked."
fi

exit 0
