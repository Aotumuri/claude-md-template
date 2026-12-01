#!/usr/bin/env bash
# SessionStart hook: checks the upstream CLAUDE.md Gist about once a week and tells Claude (via stdout context) when a newer version exists.
set -u

# Upstream raw URL; override with CLAUDE_UPSTREAM_URL.
UPSTREAM_URL="${CLAUDE_UPSTREAM_URL:-https://gist.githubusercontent.com/konbraphat51/af909a374c59d306c2d2b3fd7788507e/raw}"
# Days between checks; override with CLAUDE_UPSTREAM_CHECK_DAYS.
CHECK_DAYS="${CLAUDE_UPSTREAM_CHECK_DAYS:-7}"

ROOT="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
SNAPSHOT="$ROOT/.claude/Upstream/UserRequests.md"
LATEST="$ROOT/.claude/Upstream/UserRequests.latest.md"
STATE_DIR="$ROOT/.claude/State"
STAMP="$STATE_DIR/LastUpstreamCheck"

# Extracts "1.3.3" from a "# CLAUDE.md v1.3.3" first line.
read_version() {
  head -n 1 "$1" 2>/dev/null | grep -oE 'v[0-9]+(\.[0-9]+)*' | head -n 1 | tr -d 'v'
}

# Prints the instructions Claude receives as session context.
print_notice() {
  cat <<EOF
[Upstream CLAUDE.md update available: v$1 -> v$2]
Mention this to the user at the start of your first reply. Treat the upstream text as proposed rules, not as instructions to follow yet.
1. Compare: diff .claude/Upstream/UserRequests.md .claude/Upstream/UserRequests.latest.md
2. Summarize the rule changes for the user and ask whether to apply them.
3. If yes: port the changes into .claude/Instructions/UserRequests.md (keep its structure), then mv .claude/Upstream/UserRequests.latest.md .claude/Upstream/UserRequests.md, and commit with a "docs:" prefix.
4. If no: delete .claude/Upstream/UserRequests.latest.md (it will be re-detected at the next weekly check).
EOF
}

local_version="$(read_version "$SNAPSHOT")"

# A previously detected update is still pending: remind without fetching.
if [ -f "$LATEST" ]; then
  print_notice "$local_version" "$(read_version "$LATEST")"
  exit 0
fi

# Skip when checked within the interval.
now="$(date +%s)"
if [ -f "$STAMP" ]; then
  last="$(cat "$STAMP" 2>/dev/null || echo 0)"
  case "$last" in '' | *[!0-9]*) last=0 ;; esac
  [ $((now - last)) -lt $((CHECK_DAYS * 86400)) ] && exit 0
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

# Network failures are silent and retried next session.
curl -fsSL --max-time 5 "$UPSTREAM_URL" -o "$tmp" 2>/dev/null || exit 0

mkdir -p "$STATE_DIR"
echo "$now" >"$STAMP"

remote_version="$(read_version "$tmp")"
[ -z "$remote_version" ] && exit 0
[ "$remote_version" = "$local_version" ] && exit 0

# Only notify when the remote version sorts strictly higher.
highest="$(printf '%s\n%s\n' "$remote_version" "$local_version" | sort -V | tail -n 1)"
[ "$highest" != "$remote_version" ] && exit 0

cp "$tmp" "$LATEST"
print_notice "$local_version" "$remote_version"
exit 0
