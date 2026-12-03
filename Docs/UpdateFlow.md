# Template Update Flow

[日本語](UpdateFlow.ja.md)

The rules live in `.claude/Instructions/UserRequests.md`, imported by `CLAUDE.md`. Its first line carries a version (`# User Requests v1.0.0`). Projects created from this template check the template repo for a higher version. The hook never edits the rules itself; it saves the new file and hands Claude a checklist, so you approve every rule change.

```mermaid
sequenceDiagram
  participant U as User
  participant CC as Claude Code
  participant H as CheckUpstreamUpdate.sh
  participant R as claude-md-template repo
  U->>CC: start claude (new session)
  CC->>H: SessionStart (matcher: startup)
  alt .claude/State/UserRequests.latest.md exists
    H-->>CC: reminder (pending update)
  else checked within 7 days
    H-->>CC: (silent)
  else
    H->>R: gh api (or raw.githubusercontent.com)
    R-->>H: UserRequests.md vX.Y.Z
    H->>H: write .claude/State/LastUpstreamCheck
    alt remote version > local version
      H->>H: save .claude/State/UserRequests.latest.md
      H-->>CC: notice + checklist (session context)
    else
      H-->>CC: (silent)
    end
  end
  CC->>U: summarize diff, ask to apply
  U->>CC: yes
  CC->>CC: replace Instructions/UserRequests.md, commit (docs:)
```

## Details

- Updating the template: edit the rules, bump the first-line version, push to `main`.
- Fetch uses `gh api` first (works for private repos when logged in), then the public raw URL.
- Versions are compared with `sort -V`; only a strictly higher remote version triggers a notice.
- Network/auth errors are silent and do not update the timestamp, so the next session retries.
- `.claude/State/` is git-ignored: each machine/clone keeps its own check timestamp and pending file.
- Declining an update deletes the pending file; it is re-detected at the next weekly check.
- The `startup` matcher means resume / clear / compact do not trigger the check.
- Only the rules file is synced; changes to hooks, settings, subagents or skills reach a project when you re-run `Scripts/Install.sh` (or paste the update prompt from [SetupPrompt.md](SetupPrompt.md)).
