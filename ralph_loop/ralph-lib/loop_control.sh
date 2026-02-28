#!/bin/bash
# ralph-lib/loop_control.sh - Funções de controle do loop

if grep -q $'\r' "$0" 2>/dev/null; then sed -i 's/\r$//' "$0" 2>/dev/null || true; exec "$0" "$@"; fi

RALPH_DIR="${RALPH_DIR:-.ralph}"
STATE_FILE="$RALPH_DIR/.loop_state"

# Inicializar estado do loop
# Cria arquivo JSON com estado inicial se não existir
init_loop_state() {
    local should_recreate_state_file="false"

    if [[ ! -f "$STATE_FILE" ]]; then
        should_recreate_state_file="true"
    fi

    if [[ -f "$STATE_FILE" && ! -s "$STATE_FILE" ]]; then
        should_recreate_state_file="true"
    fi

    if [[ -f "$STATE_FILE" && -s "$STATE_FILE" ]] && command -v jq &>/dev/null; then
        if ! jq empty "$STATE_FILE" >/dev/null 2>&1; then
            should_recreate_state_file="true"
        fi
    fi

    if [[ "$should_recreate_state_file" != "true" ]]; then
        return
    fi

    cat > "$STATE_FILE" <<EOF
{
    "current_loop": 0,
    "max_iterations": ${MAX_ITERATIONS:-50},
    "started_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
    "model": "${CHOSEN_MODEL:-unknown}"
}
EOF
}

# Salvar estado da iteração atual
# Parâmetro: $1 = número da iteração atual
save_loop_state() {
    local loop_num=$1
    init_loop_state

    # Atualizar JSON usando jq (se disponível) ou fallback para recriar arquivo
    if command -v jq &>/dev/null; then
        local timestamp="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
        jq --arg loop "$loop_num" --arg ts "$timestamp" \
           '.current_loop = ($loop | tonumber) | .last_updated = $ts' \
           "$STATE_FILE" > "$STATE_FILE.tmp" && mv "$STATE_FILE.tmp" "$STATE_FILE"
    else
        # Fallback: recriar arquivo mantendo started_at original
        local started_at="unknown"
        if [[ -f "$STATE_FILE" ]]; then
            started_at=$(grep 'started_at' "$STATE_FILE" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z' || echo "unknown")
        fi

        cat > "$STATE_FILE" <<EOF
{
    "current_loop": $loop_num,
    "max_iterations": ${MAX_ITERATIONS:-50},
    "started_at": "$started_at",
    "model": "${CHOSEN_MODEL:-unknown}",
    "last_updated": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}
EOF
    fi
}

# Obter iteração atual do estado persistido
# Retorna: número da iteração ou 0 se não existir
get_current_loop() {
    if [[ ! -f "$STATE_FILE" ]]; then
        echo "0"
        return
    fi

    if command -v jq &>/dev/null; then
        jq -r '.current_loop // 0' "$STATE_FILE" 2>/dev/null || echo "0"
    else
        # Fallback: grep + regex
        grep '"current_loop"' "$STATE_FILE" | grep -oE '[0-9]+' | head -1 || echo "0"
    fi
}

# Mostrar resumo final do loop com formatação visual
show_loop_summary() {
    if [[ ! -f "$STATE_FILE" ]]; then
        echo -e "${YELLOW}⚠️  Nenhum estado de loop encontrado${NC}"
        return
    fi

    echo -e "\n${BLUE}═══════════════════════════════════════${NC}"
    echo -e "${BLUE}       📊 RESUMO DO LOOP${NC}"
    echo -e "${BLUE}═══════════════════════════════════════${NC}"

    if command -v jq &>/dev/null; then
        local started=$(jq -r '.started_at' "$STATE_FILE")
        local current=$(jq -r '.current_loop' "$STATE_FILE")
        local max=$(jq -r '.max_iterations' "$STATE_FILE")
        local model=$(jq -r '.model' "$STATE_FILE")

        echo -e "${CYAN}Início:${NC}      $started"
        echo -e "${CYAN}Término:${NC}     $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
        echo -e "${CYAN}Iterações:${NC}   $current/$max"
        echo -e "${CYAN}Modelo:${NC}      $model"
    else
        # Fallback: mostrar conteúdo bruto do JSON
        echo -e "${CYAN}Estado:${NC}"
        cat "$STATE_FILE"
    fi

    echo -e "${BLUE}═══════════════════════════════════════${NC}\n"
}

# Verificar se o loop deve parar baseado na saída do Claude
# Parâmetro: $1 = output do Claude Code
# Retorna: "true" se encontrar <promise>DONE</promise>, "false" caso contrário
should_stop_loop() {
    local claude_output="$1"

    # Verificar se contém a tag exata de conclusão
    if [[ "$claude_output" == *"<promise>DONE</promise>"* ]]; then
        echo "true"
    else
        echo "false"
    fi
}

# Exportar funções para uso no script principal
export -f init_loop_state
export -f save_loop_state
export -f get_current_loop
export -f show_loop_summary
export -f should_stop_loop
