#!/usr/bin/env bash
# Installs this template's Claude setup (rules, upstream snapshot, update-check hook) into an existing project.
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <target-project-dir>" >&2
  exit 1
fi

TEMPLATE="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="$(cd "$1" && pwd)"
IMPORT_LINE="@.claude/Instructions/UserRequests.md"

mkdir -p "$TARGET/.claude"
for dir in Instructions Upstream Hooks; do
  rm -rf "${TARGET:?}/.claude/$dir"
  cp -R "$TEMPLATE/.claude/$dir" "$TARGET/.claude/$dir"
done
rm -f "$TARGET/.claude/Upstream/UserRequests.latest.md"
chmod +x "$TARGET/.claude/Hooks/CheckUpstreamUpdate.sh"
echo "Copied .claude/{Instructions,Upstream,Hooks}"

# CLAUDE.md: create, or add the import line to an existing one.
if [ ! -f "$TARGET/CLAUDE.md" ]; then
  cp "$TEMPLATE/CLAUDE.md" "$TARGET/CLAUDE.md"
  echo "Created CLAUDE.md"
elif ! grep -qF "$IMPORT_LINE" "$TARGET/CLAUDE.md"; then
  printf '\n%s\n' "$IMPORT_LINE" >>"$TARGET/CLAUDE.md"
  echo "Appended import line to existing CLAUDE.md"
fi

# settings.json: create, or merge the SessionStart hook with jq.
SETTINGS="$TARGET/.claude/settings.json"
if [ ! -f "$SETTINGS" ]; then
  cp "$TEMPLATE/.claude/settings.json" "$SETTINGS"
  echo "Created .claude/settings.json"
elif grep -q "CheckUpstreamUpdate.sh" "$SETTINGS"; then
  echo ".claude/settings.json already has the hook"
elif command -v jq >/dev/null; then
  merged="$(jq -s '.[0] * {hooks: ((.[0].hooks // {}) + {SessionStart: ((.[0].hooks.SessionStart // []) + .[1].hooks.SessionStart)})}' "$SETTINGS" "$TEMPLATE/.claude/settings.json")"
  printf '%s\n' "$merged" >"$SETTINGS"
  echo "Merged SessionStart hook into .claude/settings.json"
else
  echo "WARNING: jq not found. Merge hooks.SessionStart from $TEMPLATE/.claude/settings.json manually." >&2
fi

# .gitignore: keep per-machine check state out of git.
touch "$TARGET/.gitignore"
grep -qxF ".claude/State/" "$TARGET/.gitignore" || echo ".claude/State/" >>"$TARGET/.gitignore"

echo "Done. Start claude in $TARGET to load the rules."
