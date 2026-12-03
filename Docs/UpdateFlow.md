# Template Update Flow

[日本語](UpdateFlow.ja.md)

The rules live in `.claude/Instructions/UserRequests.md`, imported by `CLAUDE.md`. Its first line carries a version (`# User Requests v1.1.0`). Projects created from this template check the template repo for a higher version and, when they find one, replace the rules file and commit it automatically. The only exception is a rules file with uncommitted local edits: then nothing is overwritten and Claude asks you how to merge.

```mermaid
sequenceDiagram
  participant U as User
  participant CC as Claude Code
  participant H as CheckUpstreamUpdate.sh
  participant R as claude-md-template repo
  participant G as git
  U->>CC: start claude (new session)
  CC->>H: SessionStart (matcher: startup)
  alt .claude/State/UserRequests.latest.md exists
    H-->>CC: reminder (update waiting on local edits)
  else checked within 7 days
    H-->>CC: (silent)
  else
    H->>R: gh api (or raw.githubusercontent.com)
    R-->>H: UserRequests.md vX.Y.Z
    H->>H: write .claude/State/LastUpstreamCheck
    alt remote version <= local version
      H-->>CC: (silent)
    else rules file has uncommitted edits
      H->>H: save .claude/State/UserRequests.latest.md
      H-->>CC: notice + merge checklist
      CC->>U: summarize both changes, ask how to merge
    else
      H->>H: overwrite Instructions/UserRequests.md
      H->>G: commit only that file (docs:, Co-Authored-By)
      H-->>CC: "auto-updated" notice
      CC->>CC: re-read the new rules
      CC->>U: one-line notice
    end
  end
```

## Details

- Updating the template: edit the rules, bump the first-line version, push to `main`.
- Fetch uses `gh api` first (works for private repos when logged in), then the public raw URL.
- Versions are compared with `sort -V`; only a strictly higher remote version is applied.
- The commit is `docs: update UserRequests to vX.Y.Z from claude-md-template` and includes only the rules file, so your staged work is left alone. It credits `CLAUDE_COAUTHOR` unless that is already you.
- If the commit fails (not a git repo, a merge in progress, a failing git hook), the file is still replaced and Claude is told to commit it.
- To undo an update: `git revert <commit>`. It is not re-applied until the template publishes a higher version.
- Network/auth errors are silent and do not update the timestamp, so the next session retries.
- `.claude/State/` is git-ignored: each machine/clone keeps its own check timestamp and pending file.
- The `startup` matcher means resume / clear / compact do not trigger the check.
- Only the rules file is synced; changes to hooks, settings, subagents or skills reach a project when you re-run `Scripts/Install.sh` (or paste the update prompt from the [README](../README.md)).

## Co-author hook

`.claude/Hooks/RequireCoAuthor.sh` (PreToolUse, `Bash`) blocks any `git commit` command that does not contain `Co-Authored-By: $CLAUDE_COAUTHOR`, and tells Claude the exact line to add, so Claude retries with it. It also prints that line at every session start, so Claude gets the first commit right. `CLAUDE_COAUTHOR` lives in the `env` block of `.claude/settings.json` and is chosen at install time with `--coauthor "Name <email>"` or `--no-coauthor`; override it in `.claude/settings.local.json`, or set it to `""` to turn the check off. It only checks commits Claude makes; your own terminal commits are not affected.
