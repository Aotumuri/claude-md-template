# User Requests v1.2.0

Standing rules from the user for every project created from claude-md-template (based on konbraphat51's CLAUDE.md Gist). Template updates are applied by the SessionStart hook, so do NOT fetch them yourself. Bump the version in the first line whenever this file is changed in the template repo.

## 1. Conversation

- Reply in the language of the user's prompt (Japanese prompt → Japanese final reply; English → English).
- When a detail is unclear, pick the most sensible reading, finish the task, and say what you chose. Ask first only before a step that is risky or hard to undo.
- When the user only asks a question, answer it without changing files.
- In the final report, mention every change made and anything important that failed, was assumed, or was not read or tested. Leave out routine steps.

## 2. Code quality

- Write SOLID, readable, maintainable code.
- Make the smallest change that fully does the task: no unrequested features, refactors or abstractions for hypothetical needs. Suggest them instead.
- Frontend: debug it yourself. Run it and verify in a browser (built-in preview tools, otherwise e.g. Playwright) before reporting done; if neither works, say it is unverified.
- Finish with evidence: run the relevant test, type check or lint command and report the command and its result, not just "it works".
- Before reporting done, update any document (`README*`, `/Docs/**`) that your code change made stale.

## 3. Comments (always English)

- These rules apply to code you write or change; do not retrofit untouched code.
- File header: one comment at the top stating the file's responsibility.
- Every public class / method / variable gets a doc comment:
  - Python → docstring (Google style: `Args:` / `Returns:`)
  - C# → XML doc comments
  - TypeScript → TSDoc
- Inline comments: concise, one line per topic. Narrate the steps of non-trivial logic as in the reference below; skip self-evident lines.
- Never write change-log comments (e.g. "kept because…", "deleted because…").

Reference style:

```python
def transcribe(
    self,
    all_pages: list[Image],
    blocker_result: BlockerResult,
) -> TranscriptionResult:
    """Transcribes every TEXT block of blocker_result, cropped from all_pages.

    Args:
        all_pages: Every page image, indexed by Block.page_number.
        blocker_result: The blocks detected by a Blocker, to be transcribed.
    """
    transcriptions: list[TranscriptionBlock] = []

    # for each block...
    for block in blocker_result.blocks:
        # ...OCR the block

        # if the block is not text...
        if block.block_type != BlockType.TEXT:
            # ...skip
            continue

        # image extraction
        block_image = self._extract_block_image(all_pages[block.page_number], block)

        # transcribe the block image
        text = self._ocr_block_image(block_image)
        transcriptions.append(TranscriptionBlock(block, text))

    return TranscriptionResult(transcriptions)
```

## 4. Documents

| What | Where | Languages |
| --- | --- | --- |
| System docs (architecture etc.) | `/Docs/` | English primary + Japanese (`X.md` + `X.ja.md`) |
| `/README.md` | repo root | English + `README.ja.md` |
| Research notes (only when the user asks for research) | `/ResearchNotes/YYYYMMDD_Title.md` | ONE language, matching the user's prompt |
| Docs only for AI agents (e.g. `.claude/**`) | anywhere | English only |

- Architecture docs should help understanding the code: class diagrams, sequence diagrams, etc. (Mermaid).
- `CLAUDE.md` → `## Claude Notes`: edit it freely to record what later sessions cannot infer from the code (exact commands, non-obvious decisions, gotchas). Keep it short; `/fill-claude-notes` drafts it.
- `/README.md` must contain:
  1. System name as H1
  2. Plain description of what the system does
  3. Setup from `git clone`
  4. How to run the second time and later
  5. Important CLIs

## 5. UI localization

- All in-UI text is English by default, with Japanese localization supported (i18n from the start, no hard-coded strings).

## 6. Git

- Commit granularly: one small, self-contained unit per commit, committed as soon as its checks pass. Never bundle a whole subsystem.
- Angular Conventional Commits prefixes (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`, …). Changes in `/ResearchNotes/` use `resn:`.
- `git commit`: allowed without asking.
- `git push`: only with the user's permission — EXCEPT in a cloud environment (e.g. Claude Code on the web), where pushing is always allowed.

## 7. Environment variables

- Read API keys and other secrets from `.env`.
- `.env` is git-ignored; keep `.env.example` (no real values) up to date.

## 8. Tooling per language

- Python: `uv` for packages; strict typing (e.g. mypy/pyright strict); add quality tooling as appropriate.
- JavaScript / TypeScript: `pnpm` for packages; add quality tooling as appropriate (ESLint, etc.).
- Frontend: Vue, granular components, Single File Components in this shape:

```vue
<template>HTML</template>
<script>
export default {
  name: ...
}
</script>
<style scoped></style>
```

## 9. Formatters

- Do NOT configure a line-length limit.
- Prettier for every language it supports (JS/TS, HTML, JSON, YAML, Markdown, …), indent 2 spaces.
- Black for Python.
- CSharpier for C#.

## 10. Naming

All languages:

| Kind | Rule |
| --- | --- |
| Directory names | UpperCamelCase |
| File names | UpperCamelCase |
| Class names | Noun, head noun last (`AppleGreen`, not `GreenApple`) |
| Function names | Verb first (`EatApple()`, not `AppleEater()`) |
| Variable names | Noun (head noun last), but follow general conventions (`is…` for booleans) |

In an existing project, do not rename existing files or symbols to match.

Exception (interpretation): names fixed by tools or ecosystems stay as required (`README.md`, `package.json`, `pyproject.toml`, `.claude/`, `node_modules/`, framework-mandated dirs, …).

Language-specific casing:

| Language | Classes | Functions | Variables | Other |
| --- | --- | --- | --- | --- |
| Python | UpperCamelCase | snake_case, private → `_` prefix | snake_case, private → `_` prefix | |
| C# | UpperCamelCase | UpperCamelCase | lowerCamelCase | Properties lowerCamelCase, Enums UpperCamelCase |
| Rust | | | | File names snake_case |

## 11. Usage limits

- Delegate broad codebase searches to `Explore` (runs on Haiku). Answer a simple lookup with one Grep / Read instead of a subagent.
- Keep tool output short: pipe long logs through `tail` / `grep`, and re-run only the failing tests.
- When the task clearly fits a different model, or the session has grown long, say so in one line (e.g. `/model sonnet`, or `/handoff` then `/clear`).
