# Setup Prompts

[日本語](SetupPrompt.ja.md)

Copy one block, paste it into Claude Code started in the target project, and it does the rest. Replace nothing; the prompts are self-contained.

## Install into this project (new or existing)

```text
Install the Claude Code template https://github.com/Aotumuri/claude-md-template into this repository.

1. Clone it shallowly into a temporary directory outside this repo (git clone --depth 1).
2. Run its Scripts/Install.sh with this repository's root as the argument, and show me the output.
3. If CLAUDE.md already existed, check it against the imported .claude/Instructions/UserRequests.md. Move project-specific content under "## Claude Notes" and list any rule conflicts for me to decide; do not delete my content.
4. Follow .claude/skills/FillClaudeNotes/SKILL.md to fill "## Claude Notes" (read the file directly; new skills may not be loaded in this session yet).
5. Commit in small Conventional Commits units: "chore: install claude-md-template", then "docs: fill Claude Notes".
6. Delete the temporary clone, then tell me in my language what changed and that I should restart claude so the new hooks, subagents and skills load.
```

## Update an installed project to the latest template

```text
Update this project's claude-md-template setup from https://github.com/Aotumuri/claude-md-template.

1. Clone it shallowly into a temporary directory outside this repo.
2. Diff its .claude/Instructions/UserRequests.md against ours and summarize the rule changes for me.
3. Run its Scripts/Install.sh with this repository's root (it is idempotent and keeps my settings and extra agents/skills).
4. Show git diff --stat, commit with "chore: update claude-md-template", delete the temporary clone, and tell me to restart claude.
```

## Just the usage-saving setup

For a project where you only want the usage-limit measures, not the coding rules:

```text
From https://github.com/Aotumuri/claude-md-template, copy only these into this repository: .claude/agents/ (Explore on haiku, code-reviewer and docs-syncer on sonnet), .claude/skills/Handoff/, the "env" block of .claude/settings.json, and section 11 "Usage limits and context economy" plus "Compact instructions" of .claude/Instructions/UserRequests.md (append them to our CLAUDE.md). Keep our existing files and settings. Commit with "chore: add usage-saving Claude setup".
```

See [ModelAndUsage.md](ModelAndUsage.md) for what these settings do.
