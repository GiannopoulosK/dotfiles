#!/usr/bin/env bash
# Claude Code PostToolUse hook (Edit|Write|MultiEdit).
# After Claude edits a to-do file in a .repo_state/ folder, set its first line
# to "Last Modified: YYYY-MM-DD HH:MM" (local time), adding it if missing.
# Reads the hook's JSON from stdin. Silent; never blocks the edit.
set -euo pipefail

file=$(jq -r '.tool_input.file_path // .tool_response.filePath // empty')

case "$file" in
    */.repo_state/*.txt) ;;
    *) exit 0 ;;
esac
[[ -f "$file" && ! -L "$file" ]] || exit 0

stamp="Last Modified: $(date '+%Y-%m-%d %H:%M')"

first=""
IFS= read -r first <"$file" || true
if [[ ${first,,} == "last modified:"* ]]; then
    sed -i "1s/.*/$stamp/" -- "$file"
else
    sed -i "1i $stamp\n" -- "$file"
fi
