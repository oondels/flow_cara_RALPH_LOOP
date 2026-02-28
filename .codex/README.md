# Codex Migration Notes

This folder is the Codex-equivalent model of the previous `.claude` setup.

## Mapping
- `.claude/agents/*` -> `.codex/references/agents/*`
- `.claude/skills/*` -> `.codex/skills/*`
- `.claude/hooks/*` -> `.codex/hooks/*`
- `CLAUDE.md` -> `AGENTS.md` (root)

## How to use in Codex
1. Start Codex in this project root so it picks up `AGENTS.md`.
2. Use skills from `.codex/skills/` as procedural playbooks.
3. Use checklists in `.codex/references/agents/` for deep reviews/protocols.

## MCP setup (equivalent of `.claude/settings.local.json`)
Run once, if you want the same MCP servers:

```bash
# Sequential thinking
codex mcp add sequential-thinking -- npx -y @modelcontextprotocol/server-sequential-thinking

# Fetch
codex mcp add fetch -- uvx mcp-server-fetch
```

If you are on Windows and need `cmd /c`, use:

```bash
codex mcp add sequential-thinking -- cmd /c npx -y @modelcontextprotocol/server-sequential-thinking
codex mcp add fetch -- cmd /c uvx mcp-server-fetch
```

## Hooks
Codex does not auto-load `.claude` hooks. Equivalent scripts are available:
- `.codex/hooks/master_sync_check.sh`
- `.codex/hooks/typescript_check.sh`

Recommended usage:
- Run `./.codex/hooks/master_sync_check.sh` at session start.
- Run `TOOL_FILE_PATH=<edited_file> ./.codex/hooks/typescript_check.sh` after TS edits.
