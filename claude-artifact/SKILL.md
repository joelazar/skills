---
name: claude-artifact
description: "Publish an HTML or Markdown file as a claude.ai artifact: a hosted page with a link. Use when asked for an artifact, a shareable page or report link, or to update an existing claude.ai/artifact URL."
allowed-tools: [Bash, Read, Write]
disable-model-invocation: true
---

# Claude artifact

Publishes through Claude Code (`claude -p`), which owns the only supported publish path.

1. Write the page as one self-contained file: CSS, JS, and images inline (data URIs), since only that file is uploaded. `.html` for anything interactive or visual, `.md` for plain prose.
2. Publish it:

   ```bash
   ~/.agents/skills/claude-artifact/publish.sh <file> [--title "<title>"] [--update <artifact-url>]
   ```

   Pass `--update` with the URL whenever the page already exists, so it republishes to the same link; without it every run mints a new artifact. Takes 30–90 s; set a bash timeout of 300 s.
3. Done when the script prints a `https://claude.ai/...artifact/...` URL. Give the user that URL.

## Gotchas

- **Private at birth.** Only the user can open a new artifact. Tell them to share it from the Share button in the page header; no CLI or tool can share it. Sharing survives later `--update` republishes.
- **Delete is interactive-only.** `claude -p` refuses deletes even with an allow rule. Point the user at `/artifacts` → `d` in Claude Code, or claude.ai/code/artifacts.
- **Undocumented switch.** The script relies on `CLAUDE_CODE_ARTIFACT=1`, which turns artifacts on in `-p` mode (verified on Claude Code 2.1.337). If the script reports no URL and Claude says it cannot publish, a Claude Code update probably moved the switch: check that the `init` event of `claude -p --output-format stream-json --verbose` still lists `mcp__claude-artifacts__*` tools with the variable set.
- **Static only.** One page, no backend, no routes.
