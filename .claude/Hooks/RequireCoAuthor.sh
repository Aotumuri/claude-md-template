#!/usr/bin/env bash
# PreToolUse hook (Bash): blocks a git commit whose command does not credit $CLAUDE_COAUTHOR with a Co-Authored-By trailer.
set -u

# Not configured: allow everything.
[ -z "${CLAUDE_COAUTHOR:-}" ] && exit 0

command="$(jq -r '.tool_input.command // empty' 2>/dev/null)"

# Only commands that create a commit (git commit, git -C dir commit, ...).
printf '%s' "$command" | grep -qE '(^|[;&|(]|\s)git(\s+-[cC]\s+\S+)*\s+commit(\s|$)' || exit 0

# The email identifies the co-author; accept either trailer spelling.
email="$(printf '%s' "$CLAUDE_COAUTHOR" | grep -oE '<[^>]+>')"
printf '%s' "$command" | grep -qiF "Co-Authored-By: ${CLAUDE_COAUTHOR%% <*} $email" && exit 0

# Exit code 2 blocks the tool call and shows stderr to Claude.
echo "This commit must credit the user. Add this trailer as its own line at the end of the message (or pass --trailer \"Co-Authored-By: $CLAUDE_COAUTHOR\"), then retry:" >&2
echo "Co-Authored-By: $CLAUDE_COAUTHOR" >&2
exit 2
