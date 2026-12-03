# Claude MD Template

[日本語](README.ja.md)

A template repository that gives every project the same Claude Code rules (`CLAUDE.md`), usage-saving subagents and skills that follow Anthropic's official guidance, a SessionStart hook that checks this template repo about once a week and automatically applies and commits newer rules in a derived project, and a hook that makes sure you are credited as co-author on Claude's commits.

## Quick start: paste this into Claude Code

Start `claude` in your project (new or existing) and paste:

```text
Install the Claude Code template https://github.com/Aotumuri/claude-md-template into this repository.

1. Ask me first: should every commit you make credit a co-author, and if so who ("Name <email>")?
2. Clone the template shallowly into a temporary directory outside this repo (git clone --depth 1).
3. Run its Scripts/Install.sh with this repository's root as the first argument, plus --coauthor "<my answer>" or --no-coauthor, and show me the output.
4. If CLAUDE.md already existed, check it against the imported .claude/Instructions/UserRequests.md. Move project-specific content under "## Claude Notes" and list any rule conflicts for me to decide; do not delete my content.
5. Follow .claude/skills/FillClaudeNotes/SKILL.md to fill "## Claude Notes" (read the file directly; new skills may not be loaded in this session yet).
6. Commit in small Conventional Commits units: "chore: install claude-md-template", then "docs: fill Claude Notes".
7. Delete the temporary clone, then tell me in my language what changed and that I should restart claude so the new hooks, subagents and skills load.
```

## Files

| Path | Role |
| --- | --- |
| `CLAUDE.md` | Entry point. Imports the rules and holds the per-project `## Claude Notes`. |
| `.claude/Instructions/UserRequests.md` | The rules. First line holds the version (`v1.1.0`). |
| `.claude/Hooks/CheckUpstreamUpdate.sh` | Weekly check against this template repo; applies and commits newer rules (SessionStart hook). |
| `.claude/Hooks/RequireCoAuthor.sh` | Blocks Claude's `git commit` unless it has `Co-Authored-By: $CLAUDE_COAUTHOR` (PreToolUse hook). |
| `.claude/settings.json` | Registers the hooks, sets `CLAUDE_COAUTHOR`, denies reading secret `.env` files, runs unpinned subagents on Sonnet. |
| `.claude/agents/Explore.md` | Overrides the built-in `Explore` subagent to run on Haiku instead of Opus. |
| `.claude/skills/` | `/handoff` (save state before `/clear`) and `/fill-claude-notes`. |
| `Scripts/Install.sh` | Installs the setup into an existing project. |

- [Docs/ModelAndUsage.md](Docs/ModelAndUsage.md): model choice and how the template saves usage.
- [Docs/UpdateFlow.md](Docs/UpdateFlow.md): how rule updates reach derived projects.

## Manual setup

New project — on GitHub click **Use this template**, or:

```bash
gh repo create MyProject --template <owner>/claude-md-template --private --clone
```

Existing project:

```bash
git clone https://github.com/<owner>/claude-md-template.git
```

```bash
claude-md-template/Scripts/Install.sh path/to/MyProject --coauthor "Your Name <you@example.com>"   # or --no-coauthor
```

Then replace this README with your project's own README, and run `/fill-claude-notes` in Claude Code.

## Running (second time and later)

Just start `claude` in the project. On a new session the hook runs automatically; it fetches at most once every 7 days and stays silent unless the template has a newer version, which it applies and commits for you.

To pull in hook, settings, subagent or skill changes too (the hook only syncs the rules), paste:

```text
Update this project's claude-md-template setup from https://github.com/Aotumuri/claude-md-template.

1. Clone it shallowly into a temporary directory outside this repo.
2. Diff its .claude/Instructions/UserRequests.md against ours and summarize the rule changes for me.
3. Run its Scripts/Install.sh with this repository's root (it is idempotent and keeps my settings, co-author choice and extra agents/skills).
4. Show git diff --stat, commit with "chore: update claude-md-template", delete the temporary clone, and tell me to restart claude.
```

To change the rules for all projects: edit `.claude/Instructions/UserRequests.md` in this repo, bump the version in its first line, and push.

## Important CLIs

| Command | Purpose |
| --- | --- |
| `Scripts/Install.sh <dir> [--coauthor "Name <email>" \| --no-coauthor]` | Install / re-install into another project (idempotent; keeps your settings, agents and skills). The flag turns the co-author check on or off. |
| `/handoff`, `/fill-claude-notes` | Skills: save state before `/clear`; draft the project notes. |
| `/model sonnet`, `/model opusplan` | Pick a model per task (see [ModelAndUsage](Docs/ModelAndUsage.md)). |
| `/usage`, `/context` | See what is using your allowance and context. |
| `rm -rf .claude/State && .claude/Hooks/CheckUpstreamUpdate.sh` | Force an update check now. |
| `CLAUDE_UPSTREAM_CHECK_DAYS=1` | Env var: change the check interval (days). |
| `CLAUDE_COAUTHOR` | Env var (in `.claude/settings.json`, set by the install flag): who to credit as co-author; `""` disables the check. |
| `CLAUDE_UPSTREAM_REPO=<owner/name>` | Env var: check a different template repo (e.g. a fork). `CLAUDE_UPSTREAM_BRANCH` sets the branch. |

## Credits

The rules are based on [konbraphat51's CLAUDE.md Gist](https://gist.github.com/konbraphat51/af909a374c59d306c2d2b3fd7788507e).
