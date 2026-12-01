# Claude MD Template

[日本語](README.ja.md)

A template repository that gives every project the same Claude Code rules (`CLAUDE.md`), plus a SessionStart hook that checks this template repo about once a week and asks you before applying newer rules to a derived project.

## Files

| Path | Role |
| --- | --- |
| `CLAUDE.md` | Entry point. Imports the rules and holds the per-project `## Claude Notes`. |
| `.claude/Instructions/UserRequests.md` | The rules. First line holds the version (`v1.0.0`). |
| `.claude/Hooks/CheckUpstreamUpdate.sh` | Weekly check against this template repo (SessionStart hook). |
| `.claude/settings.json` | Registers the hook. |
| `Scripts/Install.sh` | Installs the setup into an existing project. |

See [Docs/UpdateFlow.md](Docs/UpdateFlow.md) for how updates work.

## Setup

New project — on GitHub click **Use this template**, or:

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

Then replace this README with your project's own README.

## Running (second time and later)

Just start `claude` in the project. On a new session the hook runs automatically; it fetches at most once every 7 days and stays silent unless the template has a newer version.

To change the rules for all projects: edit `.claude/Instructions/UserRequests.md` in this repo, bump the version in its first line, and push.

## Important CLIs

| Command | Purpose |
| --- | --- |
| `Scripts/Install.sh <dir>` | Install / re-install into another project (idempotent). |
| `rm -rf .claude/State && .claude/Hooks/CheckUpstreamUpdate.sh` | Force an update check now. |
| `CLAUDE_UPSTREAM_CHECK_DAYS=1` | Env var: change the check interval (days). |
| `CLAUDE_UPSTREAM_REPO=<owner/name>` | Env var: check a different template repo (e.g. a fork). `CLAUDE_UPSTREAM_BRANCH` sets the branch. |

## Credits

The rules are based on [konbraphat51's CLAUDE.md Gist](https://gist.github.com/konbraphat51/af909a374c59d306c2d2b3fd7788507e).
