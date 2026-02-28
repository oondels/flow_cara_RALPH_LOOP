#!/bin/bash
# ralph-lib/playwright_mcp.sh - Playwright MCP bootstrap helpers

PLAYWRIGHT_MCP_SCRIPT_PATH="${BASH_SOURCE[0]}"
if grep -q $'\r' "$PLAYWRIGHT_MCP_SCRIPT_PATH" 2>/dev/null; then
    sed -i 's/\r$//' "$PLAYWRIGHT_MCP_SCRIPT_PATH" 2>/dev/null || true
    if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
        exec "$PLAYWRIGHT_MCP_SCRIPT_PATH" "$@"
    fi
fi

PLAYWRIGHT_MCP_SERVER_NAME="${PLAYWRIGHT_MCP_SERVER_NAME:-playwright}"
PLAYWRIGHT_MCP_COMMAND="${PLAYWRIGHT_MCP_COMMAND:-npx}"
PLAYWRIGHT_MCP_ARGS="${PLAYWRIGHT_MCP_ARGS:-@playwright/mcp@latest}"
PLAYWRIGHT_MCP_TIMEOUT_SECONDS="${PLAYWRIGHT_MCP_TIMEOUT_SECONDS:-20}"

should_enable_playwright_mcp() {
    local enabled_value="${RALPH_ENABLE_PLAYWRIGHT_MCP:-true}"
    if [[ "$enabled_value" == "true" ]]; then
        echo "true"
        return
    fi
    echo "false"
}

build_playwright_mcp_command_array() {
    local mcp_command="${PLAYWRIGHT_MCP_COMMAND}"
    local mcp_args="${PLAYWRIGHT_MCP_ARGS}"
    local args_array=()
    read -r -a args_array <<< "$mcp_args"
    echo "$mcp_command ${args_array[*]}"
}

run_command_with_optional_timeout() {
    if command -v timeout >/dev/null 2>&1; then
        timeout "${PLAYWRIGHT_MCP_TIMEOUT_SECONDS}s" "$@" 2>/dev/null || true
        return
    fi
    "$@" 2>/dev/null || true
}

ensure_playwright_mcp_for_claude() {
    if ! command -v claude >/dev/null 2>&1; then
        echo "skip"
        return
    fi
    if ! command -v "$PLAYWRIGHT_MCP_COMMAND" >/dev/null 2>&1; then
        echo "missing_mcp_command"
        return
    fi

    local current_mcp_servers
    current_mcp_servers=$(run_command_with_optional_timeout claude mcp list)
    if echo "$current_mcp_servers" | grep -iEq "^[[:space:]]*${PLAYWRIGHT_MCP_SERVER_NAME}([[:space:]:]|$)"; then
        echo "already_configured"
        return
    fi

    local command_array=()
    read -r -a command_array <<< "$(build_playwright_mcp_command_array)"
    if command -v timeout >/dev/null 2>&1; then
        timeout "${PLAYWRIGHT_MCP_TIMEOUT_SECONDS}s" claude mcp add "$PLAYWRIGHT_MCP_SERVER_NAME" -- "${command_array[@]}" >/dev/null 2>&1 || {
            echo "add_failed"
            return
        }
    fi
    if ! command -v timeout >/dev/null 2>&1; then
        claude mcp add "$PLAYWRIGHT_MCP_SERVER_NAME" -- "${command_array[@]}" >/dev/null 2>&1 || {
            echo "add_failed"
            return
        }
    fi
    echo "configured"
}

ensure_playwright_mcp_for_codex() {
    if ! command -v codex >/dev/null 2>&1; then
        echo "skip"
        return
    fi
    if ! command -v "$PLAYWRIGHT_MCP_COMMAND" >/dev/null 2>&1; then
        echo "missing_mcp_command"
        return
    fi

    local current_mcp_servers
    current_mcp_servers=$(run_command_with_optional_timeout codex mcp list)
    if echo "$current_mcp_servers" | grep -iEq "^[[:space:]]*${PLAYWRIGHT_MCP_SERVER_NAME}([[:space:]:]|$)"; then
        echo "already_configured"
        return
    fi

    local command_array=()
    read -r -a command_array <<< "$(build_playwright_mcp_command_array)"
    if command -v timeout >/dev/null 2>&1; then
        timeout "${PLAYWRIGHT_MCP_TIMEOUT_SECONDS}s" codex mcp add "$PLAYWRIGHT_MCP_SERVER_NAME" -- "${command_array[@]}" >/dev/null 2>&1 || {
            echo "add_failed"
            return
        }
    fi
    if ! command -v timeout >/dev/null 2>&1; then
        codex mcp add "$PLAYWRIGHT_MCP_SERVER_NAME" -- "${command_array[@]}" >/dev/null 2>&1 || {
            echo "add_failed"
            return
        }
    fi
    echo "configured"
}

ensure_playwright_mcp_for_engine() {
    local engine_name="$1"
    if [[ "$(should_enable_playwright_mcp)" != "true" ]]; then
        echo "disabled"
        return
    fi

    if [[ "$engine_name" == "claude" ]]; then
        ensure_playwright_mcp_for_claude
        return
    fi
    if [[ "$engine_name" == "codex" ]]; then
        ensure_playwright_mcp_for_codex
        return
    fi
    echo "unsupported_engine"
}

extract_task_section() {
    local task_id="$1"
    local tasks_path="$2"
    if [[ -z "$task_id" || -z "$tasks_path" || ! -f "$tasks_path" ]]; then
        echo ""
        return
    fi
    awk -v selected_task_id="$task_id" '
        {
            normalized_line = $0
            sub(/\r$/, "", normalized_line)
        }
        normalized_line ~ "^### " selected_task_id "$" { is_capturing=1 }
        is_capturing && normalized_line ~ /^### TASK-/ && normalized_line !~ "^### " selected_task_id "$" { exit }
        is_capturing { print normalized_line }
    ' "$tasks_path"
}

task_requires_browser_evidence() {
    local task_id="$1"
    local tasks_path="$2"
    local task_section=""
    task_section="$(extract_task_section "$task_id" "$tasks_path")"
    if [[ -z "$task_section" ]]; then
        echo "false"
        return
    fi
    if echo "$task_section" | grep -qiE "READY/IMPORT/TRAVERSAL/LIQUIDAR/REPORT"; then
        echo "true"
        return
    fi
    if echo "$task_section" | grep -qiE "pjecalc|browser|playwright|navegador"; then
        echo "true"
        return
    fi
    echo "false"
}

is_playwright_mcp_registered_for_engine() {
    local engine_name="$1"
    if [[ "$engine_name" == "claude" ]]; then
        if ! command -v claude >/dev/null 2>&1; then
            echo "false"
            return
        fi
        local current_mcp_servers=""
        current_mcp_servers=$(run_command_with_optional_timeout claude mcp list)
        if echo "$current_mcp_servers" | grep -iEq "^[[:space:]]*${PLAYWRIGHT_MCP_SERVER_NAME}([[:space:]:]|$)"; then
            echo "true"
            return
        fi
        echo "false"
        return
    fi
    if [[ "$engine_name" == "codex" ]]; then
        if ! command -v codex >/dev/null 2>&1; then
            echo "false"
            return
        fi
        local current_mcp_servers=""
        current_mcp_servers=$(run_command_with_optional_timeout codex mcp list)
        if echo "$current_mcp_servers" | grep -iEq "^[[:space:]]*${PLAYWRIGHT_MCP_SERVER_NAME}([[:space:]:]|$)"; then
            echo "true"
            return
        fi
        echo "false"
        return
    fi
    echo "false"
}

run_playwright_mcp_preflight_for_task() {
    local engine_name="$1"
    local task_id="$2"
    local tasks_path="$3"
    if [[ -z "$task_id" ]]; then
        echo "not_required"
        return
    fi
    if [[ "$(task_requires_browser_evidence "$task_id" "$tasks_path")" != "true" ]]; then
        echo "not_required"
        return
    fi
    if [[ "$(should_enable_playwright_mcp)" != "true" ]]; then
        echo "disabled"
        return
    fi

    if [[ "$(is_playwright_mcp_registered_for_engine "$engine_name")" == "true" ]]; then
        echo "ready"
        return
    fi
    if [[ "$engine_name" != "claude" && "$engine_name" != "codex" ]]; then
        echo "unsupported_engine"
        return
    fi
    if ! command -v "$PLAYWRIGHT_MCP_COMMAND" >/dev/null 2>&1; then
        echo "missing_mcp_command"
        return
    fi
    echo "missing"
}

export -f should_enable_playwright_mcp
export -f build_playwright_mcp_command_array
export -f ensure_playwright_mcp_for_claude
export -f ensure_playwright_mcp_for_codex
export -f ensure_playwright_mcp_for_engine
export -f extract_task_section
export -f task_requires_browser_evidence
export -f is_playwright_mcp_registered_for_engine
export -f run_playwright_mcp_preflight_for_task
