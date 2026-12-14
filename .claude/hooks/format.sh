#!/bin/sh
# PostToolUse (Edit|Write): `nix fmt` on the edited file. Its complaints go back to Claude
# (exit 2), so a lint or syntax error is fixed now rather than at commit time.
f=$(jq -r '.tool_input.file_path // empty')
case "$f" in
"$CLAUDE_PROJECT_DIR"/*) ;;
*) exit 0 ;; # outside the repo
esac
[ -e "$f" ] || exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0
out=$(nix fmt -- "$f" 2>&1) || {
  printf 'nix fmt failed on %s:\n%s\n' "$f" "$out" | grep -v '^warning: Git tree' >&2
  exit 2
}
