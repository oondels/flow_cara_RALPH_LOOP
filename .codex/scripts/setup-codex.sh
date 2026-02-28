#!/usr/bin/env bash
set -euo pipefail

echo "Configuring Codex MCP servers for this project..."

if command -v cmd >/dev/null 2>&1; then
    codex mcp add sequential-thinking -- cmd /c npx -y @modelcontextprotocol/server-sequential-thinking || true
    codex mcp add fetch -- cmd /c uvx mcp-server-fetch || true
else
    codex mcp add sequential-thinking -- npx -y @modelcontextprotocol/server-sequential-thinking || true
    codex mcp add fetch -- uvx mcp-server-fetch || true
fi

echo "Done. Current MCP servers:"
codex mcp list || true
