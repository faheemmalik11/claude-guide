#!/usr/bin/env bash
# PostToolUse hook on Edit|Write: formats the file just touched if this
# project already has a formatter configured for its type, so style never
# needs a human pass. Best-effort and silent, always exits 0, a missing
# formatter is not a reason to interrupt the session.
set -uo pipefail

INPUT="$(cat)"
FILE="$(printf '%s' "$INPUT" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)"
[ -n "$FILE" ] && [ -f "$FILE" ] || exit 0

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$PROJECT_DIR" || exit 0

case "$FILE" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css|*.scss|*.md)
    if [ -f .prettierrc ] || [ -f .prettierrc.json ] || [ -f .prettierrc.js ] || [ -f prettier.config.js ] \
       || { [ -f package.json ] && grep -q '"prettier"' package.json; }; then
      npx --no-install prettier --write "$FILE" >/dev/null 2>&1
    fi
    ;;
  *.py)
    if command -v black >/dev/null 2>&1; then
      black -q "$FILE" >/dev/null 2>&1
    fi
    ;;
  *.go)
    command -v gofmt >/dev/null 2>&1 && gofmt -w "$FILE" >/dev/null 2>&1
    ;;
esac

exit 0
