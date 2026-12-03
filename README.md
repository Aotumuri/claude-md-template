# Claude MD Template

[日本語](README.ja.md)

A template repository that gives every project the same Claude Code rules (`CLAUDE.md`), usage-saving subagents and skills that follow Anthropic's official guidance, a SessionStart hook that checks this template repo about once a week and automatically applies and commits newer rules in a derived project, and a hook that makes sure you are credited as co-author on Claude's commits.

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

- [Docs/SetupPrompt.md](Docs/SetupPrompt.md): prompts to paste into Claude Code to install or update.
- [Docs/ModelAndUsage.md](Docs/ModelAndUsage.md): model choice and how the template saves usage.
- [Docs/UpdateFlow.md](Docs/UpdateFlow.md): how rule updates reach derived projects.

## Setup

Quickest: start `claude` in your project and paste the install prompt from [Docs/SetupPrompt.md](Docs/SetupPrompt.md). Claude clones this repo, runs the installer, fills `## Claude Notes` and commits.

Manually — new project — on GitHub click **Use this template**, or:

```bash
gh repo create MyProject --template <owner>/claude-md-template --private --clone
```

Existing project:

```bash
git clone https://github.com/<owner>/claude-md-template.git
```

```bash
claude-md-template/Scripts/Install.sh path/to/MyProject
```

Then replace this README with your project's own README, and run `/fill-claude-notes` in Claude Code.

## Running (second time and later)

Just start `claude` in the project. On a new session the hook runs automatically; it fetches at most once every 7 days and stays silent unless the template has a newer version, which it applies and commits for you.

To change the rules for all projects: edit `.claude/Instructions/UserRequests.md` in this repo, bump the version in its first line, and push.

## Important CLIs

| Command | Purpose |
| --- | --- |
| `Scripts/Install.sh <dir>` | Install / re-install into another project (idempotent; keeps your settings, agents and skills). |
| `/handoff`, `/fill-claude-notes` | Skills: save state before `/clear`; draft the project notes. |
| `/model sonnet`, `/model opusplan` | Pick a model per task (see [ModelAndUsage](Docs/ModelAndUsage.md)). |
| `/usage`, `/context` | See what is using your allowance and context. |
| `rm -rf .claude/State && .claude/Hooks/CheckUpstreamUpdate.sh` | Force an update check now. |
| `CLAUDE_UPSTREAM_CHECK_DAYS=1` | Env var: change the check interval (days). |
| `CLAUDE_COAUTHOR` | Env var (in `.claude/settings.json`): who to credit as co-author; change it to yourself, or `""` to disable. |
| `CLAUDE_UPSTREAM_REPO=<owner/name>` | Env var: check a different template repo (e.g. a fork). `CLAUDE_UPSTREAM_BRANCH` sets the branch. |

## Credits

The rules are based on [konbraphat51's CLAUDE.md Gist](https://gist.github.com/konbraphat51/af909a374c59d306c2d2b3fd7788507e).
