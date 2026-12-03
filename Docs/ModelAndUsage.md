# Models and Usage Limits

[日本語](ModelAndUsage.ja.md)

How this template keeps Claude Code within plan usage limits, and how to tune it. Facts are from Anthropic's docs as of December 2026 (links at the end).

## How limits work

- Subscription usage is counted across all models, Claude Code sessions and claude.ai chat. "Session limit" and "weekly limit" are shared, so switching `/model` does not help; a model-specific "Opus limit" message does.
- Opus uses noticeably more of your allowance than Sonnet, and Haiku less.
- Every turn re-sends what is in context. A long session costs more per message than a fresh one, so context size matters as much as the model.

## Which model for what

| Model (alias) | Use for |
| --- | --- |
| `haiku` | Searching, reading, mechanical edits, summarizing logs |
| `sonnet` | Everyday implementation, tests and reviews (the default choice) |
| `opus` | Architecture, hard debugging, wide refactors |
| `opusplan` | Plans with Opus in plan mode, then executes with Sonnet |
| `sonnet[1m]` / `opus[1m]` | Long sessions that need a larger context window |

Switch with `/model <alias>` (Enter saves it as your default, `s` for this session only) or start with `claude --model sonnet`. `/effort low|medium|high|xhigh|max` trades depth for usage on the same model.

## What the template sets up

```mermaid
flowchart LR
  Main["Main session<br/>(your /model)"] -->|broad search| Explore["Explore<br/>haiku"]
  Main -->|review a diff| Reviewer["code-reviewer<br/>sonnet"]
  Main -->|update docs| Docs["docs-syncer<br/>sonnet"]
  Main -->|other subagents| GP["general-purpose etc.<br/>sonnet via env"]
```

| Where | Setting | Effect |
| --- | --- | --- |
| `.claude/agents/Explore.md` | `model: haiku` | Overrides the built-in Explore, which otherwise runs on Opus on a subscription |
| `.claude/agents/CodeReviewer.md`, `DocsSyncer.md` | `model: sonnet` | Reviews and doc updates in a fresh, cheaper context |
| `.claude/settings.json` | `env.CLAUDE_CODE_SUBAGENT_MODEL: "sonnet"` | Subagents without their own `model` field run on Sonnet instead of your main model |
| `.claude/skills/Handoff/` | `/handoff` | Saves the task state so you can `/clear` and continue in a small context |
| `UserRequests.md` §11 | rules | Claude reads narrowly, delegates searches, trims output, and suggests `/clear`, `/compact` or a model switch |
| `UserRequests.md` "Compact instructions" | rules | What `/compact` and auto-compact keep |
| `CLAUDE.md` | HTML comments | Comments are stripped before Claude reads the file, so guidance for humans costs no tokens |

The two skills use `disable-model-invocation: true`, so their descriptions are not loaded into context until you type the command.

## Habits that save the most

1. `/clear` between unrelated tasks. Use `/handoff` first if you will come back to the task.
2. `/compact <what to keep>` when a long task has to go on in one session.
3. Point at files (`@path/to/File.ts`) instead of pasting them.
4. Use plan mode (Shift+Tab) or `opusplan` for big changes, so the expensive model only plans.
5. Check `/usage` and `/context` to see what is using your allowance; disable unused MCP servers with `/mcp`.
6. Keep `CLAUDE.md` plus imports under about 200 lines; move long procedures into skills and file-type rules into `.claude/rules/` with `paths:`.

## Customizing

- Stronger exploration: change `model: haiku` to `sonnet` in `.claude/agents/Explore.md`, or delete the file to get the built-in Explore back.
- Subagents follow your main model: remove the `env` block from `.claude/settings.json`.
- Force one model on every subagent: also set `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` to `"1"` (this ignores each agent's `model` field).
- Pin your own default model in `.claude/settings.local.json` (git-ignored), e.g. `{ "model": "opusplan" }`, rather than in the shared settings.

## Sources

- [Manage costs effectively](https://code.claude.com/docs/en/costs)
- [Model configuration](https://code.claude.com/docs/en/model-config)
- [Create custom subagents](https://code.claude.com/docs/en/sub-agents)
- [How Claude remembers your project](https://code.claude.com/docs/en/memory)
- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices)
- [Models, usage, and limits in Claude Code](https://support.claude.com/en/articles/14552983-models-usage-and-limits-in-claude-code)
