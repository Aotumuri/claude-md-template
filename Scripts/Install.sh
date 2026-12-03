#!/usr/bin/env bash
# Installs this template's Claude setup (rules, update-check hook, settings, subagents and skills) into an existing project.
set -euo pipefail

usage() {
  echo "Usage: $0 <target-project-dir> [--coauthor \"Name <email>\" | --no-coauthor]" >&2
  exit 1
}

[ $# -ge 1 ] || usage
TARGET_ARG="$1"
shift
# Unset: keep the project's (or the template's) CLAUDE_COAUTHOR. Empty: disable the co-author check.
COAUTHOR_SET=0
COAUTHOR=""
while [ $# -gt 0 ]; do
  case "$1" in
    --coauthor) [ $# -ge 2 ] || usage; COAUTHOR_SET=1; COAUTHOR="$2"; shift 2 ;;
    --no-coauthor) COAUTHOR_SET=1; COAUTHOR=""; shift ;;
    *) usage ;;
  esac
done

TEMPLATE="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="$(cd "$TARGET_ARG" && pwd)"
IMPORT_LINE="@.claude/Instructions/UserRequests.md"

mkdir -p "$TARGET/.claude"
for dir in Instructions Hooks; do
  rm -rf "${TARGET:?}/.claude/$dir"
  cp -R "$TEMPLATE/.claude/$dir" "$TARGET/.claude/$dir"
done
chmod +x "$TARGET"/.claude/Hooks/*.sh
echo "Copied .claude/{Instructions,Hooks}"

# Subagents and skills: add or overwrite the template's own entries, keep the project's others.
mkdir -p "$TARGET/.claude/agents" "$TARGET/.claude/skills"
cp "$TEMPLATE"/.claude/agents/*.md "$TARGET/.claude/agents/"
for skill in "$TEMPLATE"/.claude/skills/*/; do
  name="$(basename "$skill")"
  rm -rf "${TARGET:?}/.claude/skills/$name"
  cp -R "$skill" "$TARGET/.claude/skills/$name"
done
echo "Copied .claude/agents and .claude/skills"

# CLAUDE.md: create, or add the import line to an existing one.
if [ ! -f "$TARGET/CLAUDE.md" ]; then
  cp "$TEMPLATE/CLAUDE.md" "$TARGET/CLAUDE.md"
  echo "Created CLAUDE.md"
elif ! grep -qF "$IMPORT_LINE" "$TARGET/CLAUDE.md"; then
  printf '\n%s\n' "$IMPORT_LINE" >>"$TARGET/CLAUDE.md"
  echo "Appended import line to existing CLAUDE.md"
fi

# settings.json: create, or deep-merge the template's settings (existing scalar values win, lists are unioned).
SETTINGS="$TARGET/.claude/settings.json"
if [ ! -f "$SETTINGS" ]; then
  cp "$TEMPLATE/.claude/settings.json" "$SETTINGS"
  echo "Created .claude/settings.json"
elif command -v jq >/dev/null; then
  merged="$(jq -s '
    def merge($a; $b):
      if ($a | type) == "object" and ($b | type) == "object" then
        reduce (($b + $a) | keys_unsorted[]) as $k ($a; .[$k] = merge($a[$k]; $b[$k]))
      elif ($a | type) == "array" and ($b | type) == "array" then
        reduce $b[] as $x ($a; if any(.[]; . == $x) then . else . + [$x] end)
      elif $a == null then $b
      else $a end;
    merge(.[0]; .[1])' "$SETTINGS" "$TEMPLATE/.claude/settings.json")"
  printf '%s\n' "$merged" >"$SETTINGS"
  echo "Merged template settings into .claude/settings.json"
else
  echo "WARNING: jq not found. Merge $TEMPLATE/.claude/settings.json into $SETTINGS manually." >&2
fi

# Co-author check: apply the choice given on the command line.
if [ "$COAUTHOR_SET" = 1 ]; then
  if command -v jq >/dev/null; then
    updated="$(jq --arg v "$COAUTHOR" '.env.CLAUDE_COAUTHOR = $v' "$SETTINGS")"
    printf '%s\n' "$updated" >"$SETTINGS"
    if [ -n "$COAUTHOR" ]; then echo "Co-author check on: $COAUTHOR"; else echo "Co-author check off"; fi
  else
    echo "WARNING: jq not found. Set env.CLAUDE_COAUTHOR in $SETTINGS manually." >&2
  fi
fi

# .gitignore: keep per-machine state and personal files out of git.
touch "$TARGET/.gitignore"
for entry in ".claude/State/" ".claude/settings.local.json" "CLAUDE.local.md"; do
  grep -qxF "$entry" "$TARGET/.gitignore" || echo "$entry" >>"$TARGET/.gitignore"
done

echo "Done. Start claude in $TARGET to load the rules."
