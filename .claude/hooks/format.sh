#!/bin/sh
# Exit 2 sends the complaints back to Claude.
f=$(jq -r '.tool_input.file_path // empty')
[ -n "$f" ] || exit 0
"$CLAUDE_PROJECT_DIR"/.agents/hooks/format-file "$f" >&2 || exit 2
