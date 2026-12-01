# Claude MD Template

[日本語](README.ja.md)

A template repository that gives every project the same Claude Code rules (`CLAUDE.md`), plus a SessionStart hook that checks the [upstream Gist](https://gist.github.com/konbraphat51/af909a374c59d306c2d2b3fd7788507e) about once a week and asks you before applying new rules.

## Files

| Path | Role |
| --- | --- |
| `CLAUDE.md` | Entry point. Imports the rules and holds the per-project `## Claude Notes`. |
| `.claude/Instructions/UserRequests.md` | The rules, restructured for Claude. |
| `.claude/Upstream/UserRequests.md` | Raw upstream snapshot (baseline for diffs). |
| `.claude/Hooks/CheckUpstreamUpdate.sh` | Weekly upstream check (SessionStart hook). |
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

Just start `claude` in the project. On a new session the hook runs automatically; it fetches at most once every 7 days and stays silent unless a newer upstream version exists.

## Important CLIs

| Command | Purpose |
| --- | --- |
| `Scripts/Install.sh <dir>` | Install / re-install into another project (idempotent). |
| `rm -rf .claude/State && .claude/Hooks/CheckUpstreamUpdate.sh` | Force an update check now. |
| `CLAUDE_UPSTREAM_CHECK_DAYS=1` | Env var: change the check interval (days). |
| `CLAUDE_UPSTREAM_URL=<raw-url>` | Env var: use a different upstream (e.g. your own fork of the Gist). |
