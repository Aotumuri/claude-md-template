# Upstream Update Flow

[日本語](UpdateFlow.ja.md)

Rules live in two forms: the raw upstream snapshot (`.claude/Upstream/UserRequests.md`) and the Claude-friendly version (`.claude/Instructions/UserRequests.md`) that `CLAUDE.md` imports. The hook never edits the rules itself; it only detects a new upstream version and hands Claude a checklist, so you approve every rule change.

```mermaid
sequenceDiagram
  participant U as User
  participant CC as Claude Code
  participant H as CheckUpstreamUpdate.sh
  participant G as Gist
  U->>CC: start claude (new session)
  CC->>H: SessionStart (matcher: startup)
  alt UserRequests.latest.md exists
    H-->>CC: reminder (pending update)
  else checked within 7 days
    H-->>CC: (silent)
  else
    H->>G: curl raw (5s timeout)
    G-->>H: CLAUDE.md vX.Y.Z
    H->>H: write .claude/State/LastUpstreamCheck
    alt remote version > snapshot version
      H->>H: save UserRequests.latest.md
      H-->>CC: notice + checklist (session context)
    else
      H-->>CC: (silent)
    end
  end
  CC->>U: summarize diff, ask to apply
  U->>CC: yes
  CC->>CC: port into Instructions/UserRequests.md, replace snapshot, commit (docs:)
```

## Details

- Version comes from the first line of the upstream file (`# CLAUDE.md v1.3.3`), compared with `sort -V`.
- Network errors are silent and do not update the timestamp, so the next session retries.
- `.claude/State/` is git-ignored: each machine/clone keeps its own check timestamp.
- Declining an update deletes `UserRequests.latest.md`; it is re-detected at the next weekly check.
- The `startup` matcher means resume / clear / compact do not trigger the check.
