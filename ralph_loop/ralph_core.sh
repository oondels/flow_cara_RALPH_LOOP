#!/bin/bash
# ralph_core.sh - Core Loop Logic for Ralph
# Handles the iterative execution of tasks, using Claude Code (agent)

# ============================================================================
# Auto-fix CRLF line endings (Windows compatibility)
# ============================================================================
if grep -q $'\r' "$0" 2>/dev/null; then
    sed -i 's/\r$//' "$0" 2>/dev/null || true
    exec "$0" "$@"
fi
# Cores para a interface TUI
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# ============================================================================
# NOVO: Carregar biblioteca auxiliar
# ============================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/ralph-lib/loop_control.sh"
source "$SCRIPT_DIR/ralph-lib/playwright_mcp.sh"
source "$SCRIPT_DIR/ralph-lib/project_config.sh"

# ============================================================================
# REGISTRY INTEGRATION: Track this loop
# ============================================================================
# Always source registry if we have a run ID
if [[ -n "$RALPH_RUN_ID" ]] || [[ "$RALPH_WORKER_MODE" == "true" ]]; then
    source "$SCRIPT_DIR/ralph-lib/registry.sh"
    
    # Determine the run ID to use
    ACTIVE_RUN_ID="${RALPH_WORKER_RUN_ID:-$RALPH_RUN_ID}"
    
    if [[ -n "$ACTIVE_RUN_ID" ]]; then
        # Update registry with PID
        update_run_pid "$ACTIVE_RUN_ID" "$$"
        update_run_status "$ACTIVE_RUN_ID" "in_progress"
        
        # Start heartbeat background process
        (
            while true; do
                sleep ${RALPH_HEARTBEAT_INTERVAL_SECONDS:-60}
                update_heartbeat "$ACTIVE_RUN_ID" 2>/dev/null || break
            done
        ) &
        HEARTBEAT_PID=$!
        
        # Track current claim for cleanup (parallel mode only)
        CURRENT_CLAIM_TASK_ID=""
        
        # Cleanup on exit
        ralph_cleanup() {
            if [[ -n "$HEARTBEAT_PID" ]]; then
                kill $HEARTBEAT_PID 2>/dev/null
            fi
            if [[ -n "$CURRENT_CLAIM_TASK_ID" ]]; then
                release_claim "$CURRENT_CLAIM_TASK_ID"
            fi
            if [[ -n "$ACTIVE_RUN_ID" ]]; then
                if [[ "$RALPH_WORKER_MODE" == "true" ]]; then
                    update_run_status "$ACTIVE_RUN_ID" "ready_for_merge"
                else
                    update_run_status "$ACTIVE_RUN_ID" "completed"
                fi
            fi
        }
        trap ralph_cleanup EXIT
    fi
fi

# ============================================================================
# NOVO: Configurações do Loop
# ============================================================================

# Tentar ativar virtualenv se existir
if [[ -f ".venv/bin/activate" ]]; then
    source .venv/bin/activate
fi
MAX_ITERATIONS=${MAX_ITERATIONS:-50}  # Default 50, pode ser sobrescrito via env var
RALPH_DIR=".ralph"
STATE_FILE="$RALPH_DIR/.loop_state"
LOG_DIR="$RALPH_DIR/logs"
METRICS_DIR="$RALPH_DIR/metrics"
METRICS_TMP_DIR="$METRICS_DIR/tmp"
ITERATION_LOG="$METRICS_DIR/iterations.jsonl"
REPORT_FILE="$METRICS_DIR/loop_report.md"
CURRENT_WARNINGS_FILE=""

# Criar diretórios necessários
mkdir -p "$RALPH_DIR" "$LOG_DIR" "$METRICS_DIR" "$METRICS_TMP_DIR"

init_report_file() {
    if [[ -f "$REPORT_FILE" ]]; then
        return
    fi
    cat > "$REPORT_FILE" <<EOF
# Ralph Loop Report

Generated at: $(date -u +"%Y-%m-%dT%H:%M:%SZ")

## Summary

- Model: ${CHOSEN_MODEL:-unknown}
- Engine: ${ENGINE:-unknown}
- Max iterations: ${MAX_ITERATIONS:-0}

## Iterations

EOF
}

format_list() {
    local input_text=$1
    if [[ -z "$input_text" ]]; then
        echo "none"
        return
    fi
    echo "$input_text" | sed 's/^/- /'
}

log_runtime_warning() {
    local message=$1
    if [[ -z "$message" ]]; then
        return
    fi
    if [[ -n "$CURRENT_WARNINGS_FILE" ]]; then
        echo "$message" >> "$CURRENT_WARNINGS_FILE"
    fi
    echo -e "${YELLOW}⚠️  $message${NC}"
}

get_first_failing_task_id() {
    if [[ ! -f "$TASKS_PATH" ]]; then
        echo ""
        return
    fi
    
    # Get all failing task IDs
    # Get all failing task IDs
    local failing_tasks=$(awk '
        /^### TASK-/ { gsub(/^### /, "", $0); id=$1 }
        $1 == "-" && $2 == "id:" { id=$3; gsub(/"/, "", id) }
        /(\*\*)?passes(\*\*)?: false/ { if (id != "") { print id } }
    ' "$TASKS_PATH" | tr -d '\r')
    
    # In parallel mode, try to claim a task
    if [[ "$RALPH_WORKER_MODE" == "true" ]]; then
        for task_id in $failing_tasks; do
            local claim_result=$(acquire_claim "$task_id" "$RALPH_WORKER_RUN_ID")
            if [[ "$claim_result" == "success" ]]; then
                # Release previous claim if any
                if [[ -n "$CURRENT_CLAIM_TASK_ID" && "$CURRENT_CLAIM_TASK_ID" != "$task_id" ]]; then
                    release_claim "$CURRENT_CLAIM_TASK_ID"
                fi
                CURRENT_CLAIM_TASK_ID="$task_id"
                echo "$task_id"
                return
            fi
        done
        # No unclaimed tasks available
        echo ""
        return
    fi
    
    # Standard mode: return first failing task
    echo "$failing_tasks" | head -1 | tr -d '\r'
}

get_git_changed_files() {
    git status --porcelain 2>/dev/null | awk '{print $2}' | sort -u
}

get_new_changed_files() {
    local before_file=$1
    local after_file=$2
    if [[ ! -f "$before_file" ]]; then
        cat "$after_file"
        return
    fi
    comm -13 "$before_file" "$after_file"
}

get_last_progress_lines() {
    if [[ ! -f "$PROGRESS_PATH" ]]; then
        echo ""
        return
    fi
    tail -n 5 "$PROGRESS_PATH"
}

get_token_cost_metrics() {
    local output_file=$1
    local engine_name=$2
    local tokens_in=""
    local tokens_out=""
    local tokens_reasoning=""
    local cost_value=""
    if command -v jq &>/dev/null; then
        if [[ "$engine_name" == "opencode" ]]; then
            tokens_in=$(jq -r 'select(.type=="step_finish") | .part.tokens.input // empty' "$output_file" | tail -n 1)
            tokens_out=$(jq -r 'select(.type=="step_finish") | .part.tokens.output // empty' "$output_file" | tail -n 1)
            tokens_reasoning=$(jq -r 'select(.type=="step_finish") | .part.tokens.reasoning // empty' "$output_file" | tail -n 1)
            cost_value=$(jq -r 'select(.type=="step_finish") | .part.cost // empty' "$output_file" | tail -n 1)
        fi
        if [[ "$engine_name" == "claude" ]]; then
            tokens_in=$(jq -r 'select(.type=="result") | .usage.input_tokens // empty' "$output_file" | tail -n 1)
            tokens_out=$(jq -r 'select(.type=="result") | .usage.output_tokens // empty' "$output_file" | tail -n 1)
            tokens_reasoning=$(jq -r 'select(.type=="result") | .usage.output_tokens_details.reasoning_tokens // empty' "$output_file" | tail -n 1)
            cost_value=$(jq -r 'select(.type=="result") | .usage.cost // empty' "$output_file" | tail -n 1)
        fi
        if [[ "$engine_name" == "codex" ]]; then
            tokens_in=$(jq -r 'select(.type=="turn.completed") | .usage.input_tokens // empty' "$output_file" | tail -n 1)
            tokens_out=$(jq -r 'select(.type=="turn.completed") | (.usage.output_tokens // .usage.completion_tokens // empty)' "$output_file" | tail -n 1)
            tokens_reasoning=$(jq -r 'select(.type=="turn.completed") | (.usage.reasoning_tokens // empty)' "$output_file" | tail -n 1)
            cost_value=$(jq -r 'select(.type=="turn.completed") | (.usage.total_cost // .usage.cost // empty)' "$output_file" | tail -n 1)
        fi
    fi
    echo "${tokens_in:-unknown}|${tokens_out:-unknown}|${tokens_reasoning:-unknown}|${cost_value:-unknown}"
}

append_iteration_report() {
    local iteration=$1
    local start_iso=$2
    local end_iso=$3
    local duration_seconds=$4
    local exit_code_value=$5
    local task_before=$6
    local task_after=$7
    local changed_files=$8
    local new_files=$9
    local tokens_in=${10}
    local tokens_out=${11}
    local tokens_reasoning=${12}
    local cost_value=${13}
    local memory_kb=${14}
    local progress_tail=${15}
    local output_file=${16}
    local progressed=${17}
    local warnings=${18}

    {
        echo "### Iteration $iteration"
        echo ""

        echo "- Started: $start_iso"
        echo "- Ended: $end_iso"
        echo "- Duration (s): $duration_seconds"
        echo "- Exit code: $exit_code_value"
        echo "- Task before: ${task_before:-unknown}"
        echo "- Task after: ${task_after:-unknown}"
        echo "- Progressed: ${progressed:-unknown}"
        echo "- Tokens in: ${tokens_in:-unknown}"
        echo "- Tokens out: ${tokens_out:-unknown}"
        echo "- Tokens reasoning: ${tokens_reasoning:-unknown}"
        echo "- Cost: ${cost_value:-unknown}"
        echo "- Max RSS (KB): ${memory_kb:-unknown}"
        echo ""
        echo "Files changed (working tree):"
        echo "${changed_files:-none}"
        echo ""
        echo "New files changed in this iteration:"
        echo "${new_files:-none}"
        echo ""

        echo "Progress tail:"
        echo '```'
        echo "${progress_tail:-none}"
        echo '```'
        echo ""
        echo "Warnings:"
        echo "${warnings:-none}"
        echo ""
        echo "Output file: $output_file"
        echo ""
    } >> "$REPORT_FILE"
}

append_iteration_json() {
    local iteration=$1
    local start_iso=$2
    local end_iso=$3
    local duration_seconds=$4
    local exit_code_value=$5
    local task_before=$6
    local task_after=$7
    local tokens_in=$8
    local tokens_out=$9
    local tokens_reasoning=${10}
    local cost_value=${11}
    local memory_kb=${12}
    local warnings_count=${13}

    ITERATION_VALUE="${iteration:-0}" \
    STARTED_AT_VALUE="$start_iso" \
    ENDED_AT_VALUE="$end_iso" \
    DURATION_SECONDS_VALUE="${duration_seconds:-0}" \
    EXIT_CODE_VALUE="${exit_code_value:-0}" \
    TASK_BEFORE_VALUE="$(printf "%s" "$task_before" | tr -d '\r')" \
    TASK_AFTER_VALUE="$(printf "%s" "$task_after" | tr -d '\r')" \
    TOKENS_IN_VALUE="$tokens_in" \
    TOKENS_OUT_VALUE="$tokens_out" \
    TOKENS_REASONING_VALUE="$tokens_reasoning" \
    COST_VALUE="$cost_value" \
    MAX_RSS_KB_VALUE="$memory_kb" \
    WARNINGS_COUNT_VALUE="${warnings_count:-0}" \
    python3 -c '
import json
import os
import sys

payload = {
    "iteration": int(os.environ.get("ITERATION_VALUE", "0") or "0"),
    "started_at": os.environ.get("STARTED_AT_VALUE", ""),
    "ended_at": os.environ.get("ENDED_AT_VALUE", ""),
    "duration_seconds": float(os.environ.get("DURATION_SECONDS_VALUE", "0") or "0"),
    "exit_code": int(os.environ.get("EXIT_CODE_VALUE", "0") or "0"),
    "task_before": os.environ.get("TASK_BEFORE_VALUE", ""),
    "task_after": os.environ.get("TASK_AFTER_VALUE", ""),
    "tokens_in": os.environ.get("TOKENS_IN_VALUE", ""),
    "tokens_out": os.environ.get("TOKENS_OUT_VALUE", ""),
    "tokens_reasoning": os.environ.get("TOKENS_REASONING_VALUE", ""),
    "cost": os.environ.get("COST_VALUE", ""),
    "max_rss_kb": os.environ.get("MAX_RSS_KB_VALUE", ""),
    "warnings_count": int(os.environ.get("WARNINGS_COUNT_VALUE", "0") or "0"),
}

sys.stdout.write(json.dumps(payload, ensure_ascii=True) + "\n")
' >> "$ITERATION_LOG"
}

# ============================================================================
# NOVO: Tratamento de interrupção (Ctrl+C)
# ============================================================================
cleanup_on_exit() {
    current_loop=$(get_current_loop)
    echo -e "\n\n${YELLOW}⚠️  Loop interrompido pelo usuário${NC}"
    echo -e "${CYAN}Iterações completadas: $current_loop/$MAX_ITERATIONS${NC}"
    show_loop_summary
    exit 0
}

trap cleanup_on_exit INT TERM

# ==============================================================================
# 1. VERIFICAÇÃO DE INTEGRIDADE (CONSTITUIÇÃO E ARQUIVOS)
# ==============================================================================

clear
echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}       🤖 RALPH LOOP TUI - AGENTE AUTÔNOMO FACILITA       ${NC}"
echo -e "${BLUE}============================================================${NC}"
echo ""

CONSTITUTION_DIR="$SCRIPT_DIR"
RALPH_PROMPT="$CONSTITUTION_DIR/RALPH.md"

echo -e "${CYAN}🔍 Verificando ambiente...${NC}"

# Verifica a Constituição
if [ ! -d "$CONSTITUTION_DIR" ]; then
    echo -e "${RED}❌ ERRO FATAL: Repositório 'constitution' não encontrado em: $CONSTITUTION_DIR${NC}"
    echo "Certifique-se de clonar o repositório de constituição no diretório pai."
    exit 1
fi

if [ ! -f "$RALPH_PROMPT" ]; then
    echo -e "${RED}❌ ERRO FATAL: Arquivo mestre RALPH.md não encontrado em: $RALPH_PROMPT${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Constituição encontrada!${NC}"
echo ""

# ============================================================================
# NOVO: Configuração de Arquivos do Projeto
# ============================================================================
prompt_project_config

# Validar configuração (já define SPEC_PATH, PLAN_PATH, TASKS_PATH)
if ! validate_project_config; then
    echo -e "\n${YELLOW}⚠️  Operação cancelada.${NC} Os arquivos configurados devem existir."
    exit 1
fi

# Salvar configuração validada
save_project_config "$SPEC_PATH" "$PLAN_PATH" "$TASKS_PATH" "$ALLOWED_DIRS"

# PLAN_PATH já vem definido do validate_project_config
PLAN_FILE="$PLAN_PATH"

# Calcular caminhos no mesmo diretório do TASKS.md
TASKS_DIR=$(dirname "$TASKS_PATH")
if [[ "$TASKS_DIR" == "." ]]; then
    PROGRESS_PATH="PROGRESS.md"
    CONTEXT_FILE="CONTEXT_TASK.md"
else
    PROGRESS_PATH="$TASKS_DIR/PROGRESS.md"
    CONTEXT_FILE="$TASKS_DIR/CONTEXT_TASK.md"
fi

echo -e "${GREEN}✅ Arquivos do projeto validados!${NC}"
echo -e "   ${CYAN}SPEC:${NC} $SPEC_PATH"
echo -e "   ${CYAN}PLAN:${NC} $PLAN_FILE"
echo -e "   ${CYAN}TASKS:${NC} $TASKS_PATH"
echo -e "   ${CYAN}PROGRESS:${NC} $PROGRESS_PATH (será criado automaticamente)"
echo -e "   ${CYAN}CONTEXT:${NC} $CONTEXT_FILE (será criado automaticamente)"
echo ""

# ============================================================================
# 1.5 CONFIGURAR MAX ITERATIONS
# ============================================================================
echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║   Configuração de Limite de Iterações  ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"

read -p "Máximo de iterações [padrão: 50]: " user_max_iterations

# Validar input numérico
if [[ -n "$user_max_iterations" && "$user_max_iterations" =~ ^[0-9]+$ ]]; then
    MAX_ITERATIONS=$user_max_iterations
    echo -e "${GREEN}✓ Limite configurado: $MAX_ITERATIONS iterações${NC}\n"
elif [[ -n "$user_max_iterations" ]]; then
    echo -e "${YELLOW}⚠️  Valor inválido. Usando padrão: 50 iterações${NC}\n"
    MAX_ITERATIONS=50
else
    echo -e "${GREEN}✓ Usando padrão: $MAX_ITERATIONS iterações${NC}\n"
fi

sleep 1

# ============================================================================
# 2. SELEÇÃO DE ENGINE E MODELO
# ============================================================================
ENGINE="claude"
TOOL_CMD="claude"
OPEN_CODE_AGENT_NAME="${OPEN_CODE_AGENT_NAME:-ralph-loop-runner}"
OPEN_CODE_AGENT_ARGS=()
OPEN_CODE_AGENT_AVAILABLE="false"
OPEN_CODE_MAX_CONTINUE="${OPEN_CODE_MAX_CONTINUE:-20}"
OPEN_CODE_PROMPT_MESSAGE="${OPEN_CODE_PROMPT_MESSAGE:-Read the attached file as the full prompt. Do not ask the user for the goal. Use the TASKS file to select the next task by picking the first task where passes == false. Proceed with the loop.}"
OPEN_CODE_AGENT_FALLBACK_MESSAGE="${OPEN_CODE_AGENT_FALLBACK_MESSAGE:-Ralph OpenCode agent not found. Create it by copying constitution/ralph-lib/agents/agent/ralph-loop-runner.md to ~/.config/opencode/agent/ralph-loop-runner.md.}"
CODEX_EXEC_FLAGS="${CODEX_EXEC_FLAGS:---dangerously-bypass-approvals-and-sandbox}"
GEMINI_MODEL="${GEMINI_MODEL:-}"
GEMINI_APPROVAL_MODE="${GEMINI_APPROVAL_MODE:-yolo}"
GEMINI_USE_YOLO="${GEMINI_USE_YOLO:-false}"
GEMINI_ADAPTER="$SCRIPT_DIR/ralph-lib/adapter_gemini_events.sh"
RALPH_JSONL_LOG_PATH="${RALPH_JSONL_LOG_PATH:-}"

echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║        Seleção de Engine Ralph         ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"

echo "Engines disponíveis:"
PS3="Selecione o engine: "
select engine_option in "Claude Code" "OpenCode" "Codex CLI" "Gemini CLI" "Sair"; do
    case "$engine_option" in
        "Claude Code")
            ENGINE="claude"
            TOOL_CMD="claude"
            break
            ;;
        "OpenCode")
            ENGINE="opencode"
            TOOL_CMD="opencode"
            break
            ;;
        "Codex CLI")
            ENGINE="codex"
            TOOL_CMD="codex"
            break
            ;;
        "Gemini CLI")
            ENGINE="gemini"
            TOOL_CMD="gemini"
            break
            ;;
        "Sair")
            echo -e "${YELLOW}Saindo...${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}❌ Seleção inválida. Tente novamente.${NC}"
            ;;
    esac
done

if [[ "$ENGINE" == "claude" ]]; then
    echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║       Seleção de Modelo Claude         ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"

    MODELS=(
        "sonnet"
        "opus"
        "haiku"
    )

    echo "Modelos disponíveis:"
    PS3="Selecione o modelo: "
    select model in "${MODELS[@]}" "Sair"; do
        case "$model" in
            "Sair")
                echo -e "${YELLOW}Saindo...${NC}"
                exit 0
                ;;
            *)
                if [[ -z "$model" ]]; then
                    echo -e "${RED}❌ Seleção inválida. Tente novamente.${NC}"
                    continue
                fi
                CHOSEN_MODEL=$model
                break
                ;;
        esac
    done
fi

if [[ "$ENGINE" == "opencode" ]]; then
    echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║      Seleção de Modelo OpenCode        ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"

    MODELS=(
        "openai/gpt-5.3-codex"
        "openai/gpt-5.2-codex"
        "openai/gpt-5.2"
        "openai/gpt-5.1-codex"
        "google/gemini-2.5-pro"
        "google/gemini-2.5-flash"
    )

    echo "Modelos disponíveis:"
    PS3="Selecione o modelo: "
    select model in "${MODELS[@]}" "Sair"; do
        case "$model" in
            "Sair")
                echo -e "${YELLOW}Saindo...${NC}"
                exit 0
                ;;
            *)
                if [[ -z "$model" ]]; then
                    echo -e "${RED}❌ Seleção inválida. Tente novamente.${NC}"
                    continue
                fi
                CHOSEN_MODEL=$model
                break
                ;;
        esac
    done
fi

if [[ "$ENGINE" == "codex" ]]; then
    echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║       Seleção de Modelo Codex          ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"

    MODELS=(
        "gpt-5.3-codex"
        "gpt-5.2-codex"
        "gpt-5.2"
        "gpt-5.1-codex-max"
        "gpt-5.1-codex-mini"
    )

    echo "Modelos disponíveis:"
    PS3="Selecione o modelo: "
    select model in "${MODELS[@]}" "Sair"; do
        case "$model" in
            "Sair")
                echo -e "${YELLOW}Saindo...${NC}"
                exit 0
                ;;
            *)
                if [[ -z "$model" ]]; then
                    echo -e "${RED}❌ Seleção inválida. Tente novamente.${NC}"
                    continue
                fi
                CHOSEN_MODEL=$model
                break
                ;;
        esac
    done
fi

if [[ "$ENGINE" == "gemini" ]]; then
    echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║       Seleção de Modelo Gemini         ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"

    MODELS=(
        "gemini-3-pro-preview"
        "gemini-3-flash-preview"
        "gemini-2.5-pro"
        "gemini-2.5-flash"
        "gemini-2.5-flash-lite"
    )

    echo "Modelos comuns:"
    PS3="Selecione o modelo: "
    select model in "${MODELS[@]}" "custom" "default" "Sair"; do
        if [[ "$model" == "Sair" ]]; then
            echo -e "${YELLOW}Saindo...${NC}"
            exit 0
        fi
        if [[ "$model" == "default" ]]; then
            GEMINI_MODEL=""
            CHOSEN_MODEL="default"
            break
        fi
        if [[ "$model" == "custom" ]]; then
            read -p "Modelo Gemini (custom): " input_model
            GEMINI_MODEL="$input_model"
            CHOSEN_MODEL="default"
            if [[ -n "$GEMINI_MODEL" ]]; then
                CHOSEN_MODEL="$GEMINI_MODEL"
            fi
            break
        fi
        if [[ -n "$model" ]]; then
            GEMINI_MODEL="$model"
            CHOSEN_MODEL="$model"
            break
        fi
        echo -e "${RED}❌ Seleção inválida. Tente novamente.${NC}"
    done
fi

if [[ "$ENGINE" == "opencode" ]]; then
    if [[ -z "$CHOSEN_MODEL" ]]; then
        echo -e "${RED}❌ Modelo OpenCode não selecionado.${NC}"
        exit 1
    fi
    AVAILABLE_MODELS=$(opencode models 2>/dev/null || true)
    if ! echo "$AVAILABLE_MODELS" | grep -qx "$CHOSEN_MODEL"; then
        echo -e "${RED}❌ Modelo OpenCode inválido ou indisponível: $CHOSEN_MODEL${NC}"
        exit 1
    fi
    OPEN_CODE_AGENT_LIST=$(opencode agent list 2>/dev/null || true)
    if echo "$OPEN_CODE_AGENT_LIST" | grep -q "^${OPEN_CODE_AGENT_NAME} "; then
        OPEN_CODE_AGENT_AVAILABLE="true"
        OPEN_CODE_AGENT_ARGS=(--agent "$OPEN_CODE_AGENT_NAME")
    fi
    if [[ "$OPEN_CODE_AGENT_AVAILABLE" != "true" ]]; then
        echo -e "${RED}❌ Agente OpenCode não encontrado: $OPEN_CODE_AGENT_NAME${NC}"
        echo -e "${YELLOW}${OPEN_CODE_AGENT_FALLBACK_MESSAGE}${NC}"
        exit 1
    fi
fi

if [[ "$ENGINE" == "codex" ]]; then
    if ! command -v codex >/dev/null 2>&1; then
        echo -e "${RED}❌ Codex CLI não encontrado no PATH.${NC}"
        exit 1
    fi
    if [[ -z "$CHOSEN_MODEL" ]]; then
        echo -e "${RED}❌ Modelo Codex não selecionado.${NC}"
        exit 1
    fi
fi

if [[ "$ENGINE" == "gemini" ]]; then
    if ! command -v gemini >/dev/null 2>&1; then
        echo -e "${RED}❌ Gemini CLI não encontrado no PATH.${NC}"
        exit 1
    fi
    GEMINI_HELP_OUTPUT=$(gemini --help 2>/dev/null || true)
    if ! echo "$GEMINI_HELP_OUTPUT" | grep -q "\-p, --prompt"; then
        echo -e "${RED}❌ Gemini CLI sem suporte a -p/--prompt.${NC}"
        exit 1
    fi
    if ! echo "$GEMINI_HELP_OUTPUT" | grep -q "\-\-output-format"; then
        echo -e "${RED}❌ Gemini CLI sem suporte a --output-format.${NC}"
        exit 1
    fi
    if ! echo "$GEMINI_HELP_OUTPUT" | grep -q "\-m, --model"; then
        if [[ -n "$GEMINI_MODEL" ]]; then
            echo -e "${RED}❌ Gemini CLI sem suporte a -m/--model.${NC}"
            exit 1
        fi
    fi
fi

echo -e "${GREEN}✓ Modelo selecionado: $CHOSEN_MODEL${NC}\n"
sleep 1

PLAYWRIGHT_MCP_BOOTSTRAP_ON_START="${PLAYWRIGHT_MCP_BOOTSTRAP_ON_START:-false}"
if [[ "$PLAYWRIGHT_MCP_BOOTSTRAP_ON_START" == "true" ]]; then
    echo -e "${CYAN}ℹ️  Configurando Playwright MCP para $ENGINE...${NC}"
    PLAYWRIGHT_MCP_STATUS=$(ensure_playwright_mcp_for_engine "$ENGINE")
    if [[ "$PLAYWRIGHT_MCP_STATUS" == "configured" ]]; then
        echo -e "${GREEN}✓ Playwright MCP configurado para $ENGINE${NC}"
    fi
    if [[ "$PLAYWRIGHT_MCP_STATUS" == "already_configured" ]]; then
        echo -e "${CYAN}ℹ️  Playwright MCP já estava configurado para $ENGINE${NC}"
    fi
    if [[ "$PLAYWRIGHT_MCP_STATUS" == "disabled" ]]; then
        echo -e "${CYAN}ℹ️  Playwright MCP desativado (RALPH_ENABLE_PLAYWRIGHT_MCP=false)${NC}"
    fi
    if [[ "$PLAYWRIGHT_MCP_STATUS" == "missing_mcp_command" ]]; then
        echo -e "${YELLOW}⚠️  Playwright MCP não configurado: comando '$PLAYWRIGHT_MCP_COMMAND' indisponível${NC}"
    fi
    if [[ "$PLAYWRIGHT_MCP_STATUS" == "add_failed" ]]; then
        echo -e "${YELLOW}⚠️  Falha ao configurar Playwright MCP automaticamente${NC}"
    fi
    if [[ "$PLAYWRIGHT_MCP_STATUS" == "unsupported_engine" ]]; then
        echo -e "${CYAN}ℹ️  Engine '$ENGINE' sem bootstrap automático de Playwright MCP${NC}"
    fi
fi

echo ""
echo -e "${BLUE}============================================================${NC}"
echo -e "🚀 Configuração Pronta:"
echo -e "   📂 Pasta do Projeto: ${GREEN}$PROJECT_FILES_DIR${NC}"
echo -e "   📁 Diretórios Permitidos: ${GREEN}$ALLOWED_DIRS${NC}"
echo -e "   📜 Constituição: $RALPH_PROMPT"
echo -e "   🛠️  Engine: ${GREEN}$ENGINE${NC}"
echo -e "   🛠️  Ferramenta: ${GREEN}$TOOL_CMD${NC}"
echo -e "   🧠 Modelo: ${GREEN}$CHOSEN_MODEL${NC}"
echo -e "   🔄 Iterações: ${GREEN}$MAX_ITERATIONS${NC}"
echo -e "${BLUE}============================================================${NC}"
read -p "Pressione [Enter] para iniciar o Loop (Ctrl+C para parar)..."

# ============================================================================
# 3. INICIALIZAR ESTADO DO LOOP
# ============================================================================
init_loop_state

# ============================================================================
# 4. O RALPH LOOP COM MAX ITERATIONS
# ============================================================================
[[ ! -f "$CONTEXT_FILE" ]] && touch "$CONTEXT_FILE"
init_report_file

LOOP_NUM=1
loop_exit_reason="max_iterations"

while [[ $LOOP_NUM -le $MAX_ITERATIONS ]]; do
    clear
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  🔄 RALPH LOOP - Iteração $LOOP_NUM/$MAX_ITERATIONS${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}Timestamp:${NC} $(date +%T)"
    echo -e "${CYAN}Engine:${NC}    $ENGINE"
    echo -e "${CYAN}Modelo:${NC}    $CHOSEN_MODEL"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

    # Salvar estado atual
    save_loop_state "$LOOP_NUM"
    
    # Parallel mode: update heartbeat and claim
    if [[ "$RALPH_WORKER_MODE" == "true" ]]; then
        update_heartbeat "$RALPH_WORKER_RUN_ID" 2>/dev/null
        if [[ -n "$CURRENT_CLAIM_TASK_ID" ]]; then
            update_claim_heartbeat "$CURRENT_CLAIM_TASK_ID" 2>/dev/null
        fi
    fi
    
    start_epoch=$(date +%s)
    start_iso=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    task_before=$(get_first_failing_task_id | tr -d '\r')
    browser_preflight_status="not_required"
    skip_agent_execution="false"
    browser_preflight_message=""
    before_files="$METRICS_TMP_DIR/changed_before_$LOOP_NUM.txt"
    CURRENT_WARNINGS_FILE="$METRICS_TMP_DIR/warnings_$LOOP_NUM.txt"
    : > "$CURRENT_WARNINGS_FILE"
    get_git_changed_files > "$before_files"
    browser_preflight_status=$(run_playwright_mcp_preflight_for_task "$ENGINE" "$task_before" "$TASKS_PATH")
    if [[ "$browser_preflight_status" == "ready" ]]; then
        echo -e "${GREEN}✓ Browser preflight OK for task ${task_before:-unknown}${NC}"
    fi
    if [[ "$browser_preflight_status" == "disabled" || "$browser_preflight_status" == "unsupported_engine" || "$browser_preflight_status" == "missing_mcp_command" || "$browser_preflight_status" == "missing" ]]; then
        skip_agent_execution="true"
        browser_preflight_message="Browser preflight failed for task ${task_before:-unknown}: status=${browser_preflight_status}. Task requires browser evidence but Playwright MCP is unavailable."
        log_runtime_warning "$browser_preflight_message"
    fi

    # ========================================================================
    # Montagem do Prompt (lógica original mantida)
    # ========================================================================
    echo -e "${YELLOW}📝 Montando prompt...${NC}"
    {
        echo "--- SYSTEM PROMPT ---"
        cat "$RALPH_PROMPT"

        echo -e "\n\n--- AGENTS GUIDELINES ---"
        # Substitui caminhos relativos por absolutos
        sed "s|lib/|$CONSTITUTION_DIR/lib/|g; s|skill/|$CONSTITUTION_DIR/skill/|g; s|GUARDRAILS.md|$CONSTITUTION_DIR/GUARDRAILS.md|g" "$CONSTITUTION_DIR/AGENTS.md"

        echo -e "\n\n--- FILE LOCATIONS ---"
        echo "SPEC: $SPEC_PATH"
        echo "IMPLEMENTATION_PLAN: $PLAN_FILE"
        echo "TASKS: $TASKS_PATH"
        echo "PROGRESS: $PROGRESS_PATH (create in same directory as TASKS)"
        echo "CONTEXT: $CONTEXT_FILE"
        echo "TASKS_PATH_EXACT: $TASKS_PATH"

        echo -e "\n\n--- ALLOWED DIRECTORIES ---"
        echo "You are ONLY allowed to modify files in these directories:"
        IFS=',' read -ra DIRS <<< "$ALLOWED_DIRS"
        for dir in "${DIRS[@]}"; do
            dir=$(echo "$dir" | xargs)  # Remove espaços
            echo "- $dir"
        done
        echo ""
        echo "DO NOT modify files outside these directories without explicit user permission."

        echo -e "\n\n--- LOOP INFO ---"
        echo "Current Iteration: $LOOP_NUM/$MAX_ITERATIONS"
        echo "Progress: $(echo "scale=1; ($LOOP_NUM * 100) / $MAX_ITERATIONS" | bc)%"
        echo "Remaining: $((MAX_ITERATIONS - LOOP_NUM)) iterations"

        echo -e "\n\n--- EXECUTION DIRECTIVES ---"
        echo "Do not ask the user for the goal."
        echo "Mandatory first steps in order:"
        echo "1) Read TASKS_PATH_EXACT to find the first task where passes == false."
        echo "2) Read GUARDRAILS.md from the constitution directory."
        echo "3) Read CONTEXT file path from FILE LOCATIONS."
        echo "4) Select the first task where passes == false and write/update CONTEXT with the task id, objective, and scope."
        echo "Only after completing the four steps above, proceed with any other reads/writes/tests."
        echo "Use TASKS_PATH_EXACT for TASKS. Use the FILE LOCATIONS paths for SPEC/PLAN/TASKS/CONTEXT."
        echo "STRICT RULE: You MUST use the exact file paths provided in FILE LOCATIONS. Do NOT search for alternative TASKS.md or SPEC.md files in parent directories or other folders. Stick to the provided paths."
        echo "Do NOT mark any task as PASS unless you executed the required command and verified artifacts."
        echo "Do NOT create or move pytest tests; the workflow is CLI-driven."
        echo "For browser-dependent tasks, prefer Playwright MCP tools when available."
        echo "PJeCalc browser evidence must be step-level and explicit for: READY, IMPORT, TRAVERSAL, LIQUIDAR, REPORT."
        echo "Reject PASS if browser evidence is missing or references only temporary/session output."
    } > .ralph_runtime_prompt.md

    echo -e "${GREEN}✓ Prompt montado${NC}\n"

    # ========================================================================
    # Execução do Claude Code
    # ========================================================================
    echo -e "${CYAN}🤖 Executando Agente...${NC}\n"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    # Capturar saída para verificar condição de parada
    # Usar tee para exibir e capturar simultaneamente
    CLAUDE_OUTPUT_FILE="$RALPH_DIR/last_output.txt"
    TIME_FILE="$METRICS_TMP_DIR/time_${LOOP_NUM}.txt"
    memory_kb="unknown"
    TEE_SECONDARY_ENABLED="false"
    ADAPTER_CMD="cat"
    if [[ -n "$RALPH_JSONL_LOG_PATH" ]]; then
        TEE_SECONDARY_ENABLED="true"
    fi
    if [[ "$skip_agent_execution" == "true" ]]; then
        exit_code=96
        printf "%s\n" "$browser_preflight_message" > "$CLAUDE_OUTPUT_FILE"
    fi
    if [[ "$skip_agent_execution" != "true" ]]; then
        if [[ "$ENGINE" == "claude" ]]; then
            ADAPTER_CMD="cat"
            if [[ -x "/usr/bin/time" ]]; then
                if [[ "$TEE_SECONDARY_ENABLED" == "true" ]]; then
                    ( /usr/bin/time -v bash -c "cat .ralph_runtime_prompt.md | claude --model \"$CHOSEN_MODEL\" --dangerously-skip-permissions --print --output-format stream-json --verbose 2>&1" ) 2> "$TIME_FILE" | tee -a "$RALPH_JSONL_LOG_PATH" | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                fi
                if [[ "$TEE_SECONDARY_ENABLED" != "true" ]]; then
                    ( /usr/bin/time -v bash -c "cat .ralph_runtime_prompt.md | claude --model \"$CHOSEN_MODEL\" --dangerously-skip-permissions --print --output-format stream-json --verbose 2>&1" ) 2> "$TIME_FILE" | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                fi
            fi
            if [[ ! -s "$CLAUDE_OUTPUT_FILE" ]]; then
                if [[ "$TEE_SECONDARY_ENABLED" == "true" ]]; then
                    cat .ralph_runtime_prompt.md | claude --model "$CHOSEN_MODEL" --dangerously-skip-permissions --print --output-format stream-json --verbose 2>&1 | tee -a "$RALPH_JSONL_LOG_PATH" | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                fi
                if [[ "$TEE_SECONDARY_ENABLED" != "true" ]]; then
                    cat .ralph_runtime_prompt.md | claude --model "$CHOSEN_MODEL" --dangerously-skip-permissions --print --output-format stream-json --verbose 2>&1 | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                fi
            fi
        fi
        if [[ "$ENGINE" == "opencode" ]]; then
            ADAPTER_CMD="$SCRIPT_DIR/ralph-lib/adapter_opencode_events.sh"
            OPEN_CODE_CONTINUE_COUNT=0
            OPEN_CODE_NEEDS_CONTINUE="true"
            OPEN_CODE_CONTINUE_MODE="false"

            while [[ "$OPEN_CODE_NEEDS_CONTINUE" == "true" ]]; do
                OPEN_CODE_NEEDS_CONTINUE="false"
                if [[ "$OPEN_CODE_CONTINUE_MODE" == "false" ]]; then
                    if [[ "$TEE_SECONDARY_ENABLED" == "true" ]]; then
                        opencode run --format json --model "$CHOSEN_MODEL" "${OPEN_CODE_AGENT_ARGS[@]}" --file .ralph_runtime_prompt.md -- "$OPEN_CODE_PROMPT_MESSAGE" 2>&1 | tee -a "$RALPH_JSONL_LOG_PATH" | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                    fi
                    if [[ "$TEE_SECONDARY_ENABLED" != "true" ]]; then
                        opencode run --format json --model "$CHOSEN_MODEL" "${OPEN_CODE_AGENT_ARGS[@]}" --file .ralph_runtime_prompt.md -- "$OPEN_CODE_PROMPT_MESSAGE" 2>&1 | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                    fi
                fi
                if [[ "$OPEN_CODE_CONTINUE_MODE" == "true" ]]; then
                    if [[ "$TEE_SECONDARY_ENABLED" == "true" ]]; then
                        opencode run --continue --format json --model "$CHOSEN_MODEL" "${OPEN_CODE_AGENT_ARGS[@]}" -- "continue" 2>&1 | tee -a "$RALPH_JSONL_LOG_PATH" | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                    fi
                    if [[ "$TEE_SECONDARY_ENABLED" != "true" ]]; then
                        opencode run --continue --format json --model "$CHOSEN_MODEL" "${OPEN_CODE_AGENT_ARGS[@]}" -- "continue" 2>&1 | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                    fi
                fi

                OPEN_CODE_LAST_REASON=$(jq -r 'select(.type=="step_finish") | .part.reason // empty' "$CLAUDE_OUTPUT_FILE" | tail -n 1)
                if [[ "$OPEN_CODE_LAST_REASON" == "tool-calls" ]]; then
                    OPEN_CODE_CONTINUE_COUNT=$((OPEN_CODE_CONTINUE_COUNT + 1))
                    if [[ "$OPEN_CODE_CONTINUE_COUNT" -ge "$OPEN_CODE_MAX_CONTINUE" ]]; then
                        echo -e "${RED}❌ OpenCode excedeu o limite de continuations (${OPEN_CODE_MAX_CONTINUE}).${NC}"
                        break
                    fi
                    OPEN_CODE_NEEDS_CONTINUE="true"
                    OPEN_CODE_CONTINUE_MODE="true"
                fi
            done
        fi
        if [[ "$ENGINE" == "codex" ]]; then
            ADAPTER_CMD="$SCRIPT_DIR/ralph-lib/adapter_codex_events.sh"
            if [[ -x "/usr/bin/time" ]]; then
                if [[ "$TEE_SECONDARY_ENABLED" == "true" ]]; then
                    ( /usr/bin/time -v bash -c "cat .ralph_runtime_prompt.md | codex exec --json $CODEX_EXEC_FLAGS -m \"$CHOSEN_MODEL\" -C \"$PROJECT_FILES_DIR\" - 2>&1" ) 2> "$TIME_FILE" | tee -a "$RALPH_JSONL_LOG_PATH" | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                fi
                if [[ "$TEE_SECONDARY_ENABLED" != "true" ]]; then
                    ( /usr/bin/time -v bash -c "cat .ralph_runtime_prompt.md | codex exec --json $CODEX_EXEC_FLAGS -m \"$CHOSEN_MODEL\" -C \"$PROJECT_FILES_DIR\" - 2>&1" ) 2> "$TIME_FILE" | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                fi
            fi
            if [[ ! -s "$CLAUDE_OUTPUT_FILE" ]]; then
                if [[ "$TEE_SECONDARY_ENABLED" == "true" ]]; then
                    cat .ralph_runtime_prompt.md | codex exec --json $CODEX_EXEC_FLAGS -m "$CHOSEN_MODEL" -C "$PROJECT_FILES_DIR" - 2>&1 | tee -a "$RALPH_JSONL_LOG_PATH" | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                fi
                if [[ "$TEE_SECONDARY_ENABLED" != "true" ]]; then
                    cat .ralph_runtime_prompt.md | codex exec --json $CODEX_EXEC_FLAGS -m "$CHOSEN_MODEL" -C "$PROJECT_FILES_DIR" - 2>&1 | "$ADAPTER_CMD" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
                fi
            fi
        fi
        if [[ "$ENGINE" == "gemini" ]]; then
            ADAPTER_CMD="$GEMINI_ADAPTER"
            GEMINI_MODEL_FLAG=""
            if [[ -n "$GEMINI_MODEL" ]]; then
                GEMINI_MODEL_FLAG="-m \"$GEMINI_MODEL\""
            fi
            GEMINI_APPROVAL_FLAG=""
            if [[ -n "$GEMINI_APPROVAL_MODE" ]]; then
                GEMINI_APPROVAL_FLAG="--approval-mode \"$GEMINI_APPROVAL_MODE\""
            fi
            GEMINI_YOLO_FLAG=""
            if [[ "$GEMINI_USE_YOLO" == "true" && -n "$GEMINI_APPROVAL_MODE" ]]; then
                log_runtime_warning "Gemini: --yolo e --approval-mode não podem ser usados juntos. Usando apenas --approval-mode."
                GEMINI_USE_YOLO="false"
            fi
            if [[ "$GEMINI_USE_YOLO" == "true" ]]; then
                GEMINI_YOLO_FLAG="--yolo"
            fi
            if [[ -x "/usr/bin/time" ]]; then
                if [[ "$TEE_SECONDARY_ENABLED" == "true" ]]; then
                    ( /usr/bin/time -v bash -c "set -o pipefail; cat .ralph_runtime_prompt.md | gemini -p \" \" --output-format stream-json $GEMINI_MODEL_FLAG $GEMINI_APPROVAL_FLAG $GEMINI_YOLO_FLAG 2>&1 | tee -a \"$RALPH_JSONL_LOG_PATH\" | \"$GEMINI_ADAPTER\" | tee \"$CLAUDE_OUTPUT_FILE\" | \"$SCRIPT_DIR/ralph-lib/json_renderer.sh\"" ) 2> "$TIME_FILE"
                fi
                if [[ "$TEE_SECONDARY_ENABLED" != "true" ]]; then
                    ( /usr/bin/time -v bash -c "set -o pipefail; cat .ralph_runtime_prompt.md | gemini -p \" \" --output-format stream-json $GEMINI_MODEL_FLAG $GEMINI_APPROVAL_FLAG $GEMINI_YOLO_FLAG 2>&1 | \"$GEMINI_ADAPTER\" | tee \"$CLAUDE_OUTPUT_FILE\" | \"$SCRIPT_DIR/ralph-lib/json_renderer.sh\"" ) 2> "$TIME_FILE"
                fi
            fi
            if [[ ! -s "$CLAUDE_OUTPUT_FILE" ]]; then
                if [[ "$TEE_SECONDARY_ENABLED" == "true" ]]; then
                    bash -c "set -o pipefail; cat .ralph_runtime_prompt.md | gemini -p \" \" --output-format stream-json $GEMINI_MODEL_FLAG $GEMINI_APPROVAL_FLAG $GEMINI_YOLO_FLAG 2>&1 | tee -a \"$RALPH_JSONL_LOG_PATH\" | \"$GEMINI_ADAPTER\" | tee \"$CLAUDE_OUTPUT_FILE\" | \"$SCRIPT_DIR/ralph-lib/json_renderer.sh\""
                fi
                if [[ "$TEE_SECONDARY_ENABLED" != "true" ]]; then
                    bash -c "set -o pipefail; cat .ralph_runtime_prompt.md | gemini -p \" \" --output-format stream-json $GEMINI_MODEL_FLAG $GEMINI_APPROVAL_FLAG $GEMINI_YOLO_FLAG 2>&1 | \"$GEMINI_ADAPTER\" | tee \"$CLAUDE_OUTPUT_FILE\" | \"$SCRIPT_DIR/ralph-lib/json_renderer.sh\""
                fi
            fi
        fi
        exit_code=$?
    fi
    if [[ $exit_code -ne 0 ]]; then
        log_runtime_warning "Provider returned non-zero exit code: $exit_code"
    fi

    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

    # Verificar se Claude falhou
    if [[ $exit_code -ne 0 ]]; then
        echo -e "${RED}⚠️  Claude retornou erro (código: $exit_code)${NC}"
        if [[ "$skip_agent_execution" != "true" ]]; then
            echo -e "${YELLOW}Pressione Enter para continuar ou Ctrl+C para sair...${NC}"
            read -r
        fi
    else
        echo -e "${GREEN}✅ Iteração $LOOP_NUM concluída com sucesso${NC}"
    fi

    end_epoch=$(date +%s)
    end_iso=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    duration_seconds=$((end_epoch - start_epoch))
    after_files="$METRICS_TMP_DIR/changed_after_$LOOP_NUM.txt"
    get_git_changed_files > "$after_files"
    changed_files_raw=$(cat "$after_files")
    new_files_raw=$(get_new_changed_files "$before_files" "$after_files")
    changed_files=$(format_list "$changed_files_raw")
    new_files=$(format_list "$new_files_raw")
    task_after=$(get_first_failing_task_id | tr -d '\r')
    progress_tail_raw=$(get_last_progress_lines)
    progress_tail=$(printf "%s" "$progress_tail_raw")
    tokens_raw=$(get_token_cost_metrics "$CLAUDE_OUTPUT_FILE" "$ENGINE")
    tokens_in=$(echo "$tokens_raw" | cut -d'|' -f1)
    tokens_out=$(echo "$tokens_raw" | cut -d'|' -f2)
    tokens_reasoning=$(echo "$tokens_raw" | cut -d'|' -f3)
    cost_value=$(echo "$tokens_raw" | cut -d'|' -f4)
    if [[ -f "$TIME_FILE" ]]; then
        memory_kb=$(awk -F: '/Maximum resident set size/ {gsub(/ /,"",$2); print $2; exit}' "$TIME_FILE")
    fi
    progressed="unknown"
    if [[ -n "$task_before" ]]; then
        progressed="no"
        if [[ "$task_after" != "$task_before" ]]; then
            progressed="yes"
        fi
    fi
    warnings_raw=""
    warnings_count=0
    if [[ -f "$CURRENT_WARNINGS_FILE" ]]; then
        warnings_raw=$(cat "$CURRENT_WARNINGS_FILE")
        if [[ -n "$warnings_raw" ]]; then
            warnings_count=$(printf "%s" "$warnings_raw" | wc -l | tr -d ' ')
        fi
    fi
    warnings_formatted=$(format_list "$warnings_raw")
    append_iteration_json "$LOOP_NUM" "$start_iso" "$end_iso" "$duration_seconds" "$exit_code" "$task_before" "$task_after" "$tokens_in" "$tokens_out" "$tokens_reasoning" "$cost_value" "$memory_kb" "$warnings_count"
    append_iteration_report "$LOOP_NUM" "$start_iso" "$end_iso" "$duration_seconds" "$exit_code" "$task_before" "$task_after" "$changed_files" "$new_files" "$tokens_in" "$tokens_out" "$tokens_reasoning" "$cost_value" "$memory_kb" "$progress_tail" "$CLAUDE_OUTPUT_FILE" "$progressed" "$warnings_formatted"

    if [[ "$skip_agent_execution" == "true" ]]; then
        loop_exit_reason="browser_preflight_failed"
        break
    fi

    # Verificar condição de parada antecipada
    if [[ -f "$CLAUDE_OUTPUT_FILE" ]]; then
        claude_output=$(cat "$CLAUDE_OUTPUT_FILE")
        if [[ $(should_stop_loop "$claude_output") == "true" ]]; then
            if [[ -z "$task_after" ]]; then
                loop_exit_reason="all_tasks_completed"
            fi
            if [[ -n "$task_after" ]]; then
                loop_exit_reason="agent_done_with_pending_tasks"
            fi
            break
        fi
    fi

    # Incrementar contador
    ((LOOP_NUM++))

    # Pausa entre iterações (se não for a última)
    if [[ $LOOP_NUM -le $MAX_ITERATIONS ]]; then
        echo -e "\n${YELLOW}Próxima iteração em 3 segundos... (Ctrl+C para sair)${NC}"
        sleep 3
    fi
done

# ============================================================================
# Fim do loop - mostrar resumo
# ============================================================================
if [[ "$loop_exit_reason" == "all_tasks_completed" ]]; then
    echo -e "\n${GREEN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}  🎉 TODAS AS TAREFAS CONCLUÍDAS!${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}\n"
fi

if [[ "$loop_exit_reason" == "agent_done_with_pending_tasks" ]]; then
    echo -e "\n${YELLOW}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}  ⚠️  LOOP ENCERRADO PELO AGENTE COM TAREFAS PENDENTES${NC}"
    echo -e "${YELLOW}═══════════════════════════════════════════════════════════${NC}\n"
fi

if [[ "$loop_exit_reason" == "max_iterations" ]]; then
    echo -e "\n${YELLOW}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}  ⏹️  LOOP ENCERRADO POR LIMITE DE ITERAÇÕES${NC}"
    echo -e "${YELLOW}═══════════════════════════════════════════════════════════${NC}\n"
fi

if [[ "$loop_exit_reason" == "browser_preflight_failed" ]]; then
    echo -e "\n${RED}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${RED}  ❌ LOOP ENCERRADO: BROWSER PREFLIGHT FALHOU${NC}"
    echo -e "${RED}═══════════════════════════════════════════════════════════${NC}\n"
fi

show_loop_summary

echo -e "${CYAN}Logs salvos em: $LOG_DIR${NC}"
echo -e "${CYAN}Estado do loop: $STATE_FILE${NC}\n"
OPEN_CODE_MAX_CONTINUE="${OPEN_CODE_MAX_CONTINUE:-20}"
