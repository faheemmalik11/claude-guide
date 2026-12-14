#!/usr/bin/env bash
# PreToolUse hook on Bash(git commit *): a commit must not go through with
# failing tests, a bot/author mention, or an overlong subject line. Exit 2
# sends the reason to stderr and blocks the tool call, Claude has to fix it
# and retry. git commit/push are never in permissions.allow, so the human
# approval prompt still fires every time regardless of what this decides.
set -uo pipefail

INPUT="$(cat)"
COMMAND="$(printf '%s' "$INPUT" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)"

printf '%s' "$COMMAND" | grep -qE '\bgit\s+commit\b' || exit 0

if printf '%s' "$COMMAND" | python3 -c '
import re, sys
command = sys.stdin.read()
patterns = [r"co-authored-by", r"generated\s*(with|by)", r"(?<![./])\banthropic\b", r"(?<![./])\bclaude\b", "🤖"]
sys.exit(0 if any(re.search(p, command, re.IGNORECASE) for p in patterns) else 1)
'; then
  echo "Commit message must not mention any bot, author, or tool. Remove that and retry with a message about the fix only." >&2
  exit 2
fi

SUBJECT="$(printf '%s' "$COMMAND" | python3 -c '
import re, sys
m = re.search(r"-m\s+[\"'"'"'](.*?)[\"'"'"']", sys.stdin.read())
print(m.group(1) if m else "")
')"
if [ -n "$SUBJECT" ] && [ "${#SUBJECT}" -gt 72 ]; then
  echo "Commit subject is ${#SUBJECT} chars, keep it under 72 and about the fix only." >&2
  exit 2
fi

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$PROJECT_DIR" || exit 0

run_tests() {
  if [ -f package.json ] && grep -q '"test"' package.json && ! grep -q 'Error: no test specified' package.json; then
    if [ -f bun.lockb ]; then bun run test
    elif [ -f pnpm-lock.yaml ]; then pnpm test
    elif [ -f yarn.lock ]; then yarn test
    else npm test
    fi
    return $?
  fi
  if [ -f pyproject.toml ] || [ -f pytest.ini ] || [ -f setup.cfg ]; then
    pytest
    return $?
  fi
  return 0
}

OUTPUT="$(run_tests 2>&1)"
STATUS=$?

if [ "$STATUS" -ne 0 ]; then
  echo "Tests failed, fix them before committing:" >&2
  echo "$OUTPUT" | tail -40 >&2
  exit 2
fi

exit 0
