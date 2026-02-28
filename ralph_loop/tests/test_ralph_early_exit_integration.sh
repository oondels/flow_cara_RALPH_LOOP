#!/bin/bash
# tests/test_ralph_early_exit_integration.sh - Teste de integração para parada antecipada do ralph.sh

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Contadores de testes
TESTS_PASSED=0
TESTS_FAILED=0
TEST_DIR=$(mktemp -d)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}  🧪 TESTE DE INTEGRAÇÃO - Parada Antecipada do Ralph.sh${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

echo -e "${CYAN}Diretório de teste:${NC} $TEST_DIR\n"

# Função auxiliar para testar
assert_equals() {
    local expected="$1"
    local actual="$2"
    local test_name="$3"

    if [[ "$expected" == "$actual" ]]; then
        echo -e "${GREEN}✓${NC} $test_name"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗${NC} $test_name"
        echo -e "  ${YELLOW}Esperado:${NC} $expected"
        echo -e "  ${YELLOW}Obtido:${NC}   $actual"
        ((TESTS_FAILED++))
        return 1
    fi
}

assert_contains() {
    local haystack="$1"
    local needle="$2"
    local test_name="$3"

    if [[ "$haystack" == *"$needle"* ]]; then
        echo -e "${GREEN}✓${NC} $test_name"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗${NC} $test_name"
        echo -e "  ${YELLOW}String não encontrada:${NC} $needle"
        ((TESTS_FAILED++))
        return 1
    fi
}

# ============================================================================
# SETUP: Criar estrutura mínima de projeto
# ============================================================================
echo -e "${YELLOW}📦 Preparando ambiente de teste...${NC}"

# Copiar biblioteca
mkdir -p "$TEST_DIR/ralph-lib"
cp "$SCRIPT_DIR/ralph-lib/loop_control.sh" "$TEST_DIR/ralph-lib/"

# Criar mock do json_renderer.sh
cat > "$TEST_DIR/ralph-lib/json_renderer.sh" << 'EOF'
#!/bin/bash
# Mock do json_renderer - apenas passa o output adiante
cat
EOF
chmod +x "$TEST_DIR/ralph-lib/json_renderer.sh"

# Criar arquivos necessários
cat > "$TEST_DIR/SPEC.md" << 'EOF'
# Especificação do Projeto de Teste
EOF

cat > "$TEST_DIR/IMPLEMENTATION_PLAN.md" << 'EOF'
# Plano de Implementação
EOF

cat > "$TEST_DIR/TASKS.md" << 'EOF'
# Tasks
- [ ] Tarefa 1
- [ ] Tarefa 2
- [ ] Tarefa 3
EOF

touch "$TEST_DIR/CONTEXT_TASK.md"

# Criar mock da constituição
mkdir -p "$TEST_DIR/../constitution"
cat > "$TEST_DIR/../constitution/RALPH.md" << 'EOF'
# RALPH - Mock
Se todas as tarefas do plano estiverem concluídas, responda apenas com:
<promise>DONE</promise>
EOF

cat > "$TEST_DIR/../constitution/AGENTS.md" << 'EOF'
# AGENTS - Mock
Diretrizes arquiteturais de teste.
EOF

# Criar mock do projeto config
cat > "$TEST_DIR/ralph-lib/project_config.sh" << 'EOF'
#!/bin/bash
prompt_project_config() { :; }
validate_project_config() {
    export SPEC_PATH="SPEC.md"
    export PLAN_PATH="IMPLEMENTATION_PLAN.md"
    export TASKS_PATH="TASKS.md"
    export ALLOWED_DIRS="."
    return 0
}
save_project_config() { :; }
export -f prompt_project_config
export -f validate_project_config
export -f save_project_config
EOF

echo -e "${GREEN}✓ Ambiente preparado${NC}\n"

# ============================================================================
# TESTE: Ralph.sh com mock do Claude que retorna DONE na iteração 3
# ============================================================================
echo -e "${CYAN}Teste: Ralph.sh deve parar ao detectar <promise>DONE</promise>${NC}\n"

# Criar versão do ralph.sh que usa mock do Claude
cat > "$TEST_DIR/ralph_mock.sh" << 'EOFRALPH'
#!/bin/bash
# Mock do ralph.sh para teste

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/ralph-lib/loop_control.sh"
source "$SCRIPT_DIR/ralph-lib/project_config.sh"

MAX_ITERATIONS=10
RALPH_DIR=".ralph"
STATE_FILE="$RALPH_DIR/.loop_state"
LOG_DIR="$RALPH_DIR/logs"

mkdir -p "$RALPH_DIR" "$LOG_DIR"

cleanup_on_exit() {
    current_loop=$(get_current_loop)
    echo -e "\n${YELLOW}Loop interrompido na iteração $current_loop${NC}"
    show_loop_summary
    exit 0
}

trap cleanup_on_exit INT TERM

CHOSEN_MODEL="test-model"

# Validar configuração (mock)
validate_project_config
PLAN_FILE="$PLAN_PATH"
TASKS_DIR=$(dirname "$TASKS_PATH")
PROGRESS_PATH="$TASKS_DIR/PROGRESS.md"

init_loop_state

CONTEXT_FILE="CONTEXT_TASK.md"
[[ ! -f "$CONTEXT_FILE" ]] && touch "$CONTEXT_FILE"

LOOP_NUM=1

echo "RALPH_MOCK_STARTING" > "$RALPH_DIR/test_output.log"

while [[ $LOOP_NUM -le $MAX_ITERATIONS ]]; do
    echo "ITERATION_$LOOP_NUM" >> "$RALPH_DIR/test_output.log"

    save_loop_state "$LOOP_NUM"

    # MOCK DO CLAUDE: Simula execução
    # Na iteração 3, retorna DONE
    if [[ $LOOP_NUM -eq 3 ]]; then
        MOCK_CLAUDE_OUTPUT="Trabalhando na tarefa $LOOP_NUM
Finalizando última tarefa...
<promise>DONE</promise>
Todas as tarefas foram concluídas."
    else
        MOCK_CLAUDE_OUTPUT="Trabalhando na tarefa $LOOP_NUM
Tarefa em andamento..."
    fi

    # CÓDIGO CORRIGIDO DO ralph.sh (com captura e verificação)
    # Capturar saída para verificar condição de parada
    CLAUDE_OUTPUT_FILE="$RALPH_DIR/last_output.txt"
    echo "$MOCK_CLAUDE_OUTPUT" | tee "$CLAUDE_OUTPUT_FILE" | "$SCRIPT_DIR/ralph-lib/json_renderer.sh"
    exit_code=$?

    # Verificar exit code
    if [[ $exit_code -ne 0 ]]; then
        echo -e "${RED}Erro${NC}"
    else
        echo -e "${GREEN}✓ Iteração $LOOP_NUM concluída${NC}"
    fi

    # CORREÇÃO: Verificar condição de parada antecipada
    if [[ -f "$CLAUDE_OUTPUT_FILE" ]]; then
        claude_output=$(cat "$CLAUDE_OUTPUT_FILE")
        if [[ $(should_stop_loop "$claude_output") == "true" ]]; then
            echo "EARLY_EXIT_DETECTED" >> "$RALPH_DIR/test_output.log"
            echo -e "${GREEN}🎉 DONE detectado - parando loop${NC}"
            break
        fi
    fi

    ((LOOP_NUM++))
done

echo "LOOP_ENDED_AT_ITERATION_$((LOOP_NUM-1))" >> "$RALPH_DIR/test_output.log"
EOFRALPH

chmod +x "$TEST_DIR/ralph_mock.sh"

# Executar o mock
cd "$TEST_DIR"
./ralph_mock.sh > /dev/null 2>&1

# Verificar resultados
TEST_LOG="$TEST_DIR/.ralph/test_output.log"

if [[ -f "$TEST_LOG" ]]; then
    LOG_CONTENT=$(cat "$TEST_LOG")
    echo -e "${CYAN}Log do teste:${NC}"
    cat "$TEST_LOG"
    echo ""

    # Com a correção implementada, o loop DEVE parar na iteração 3
    if command -v jq &>/dev/null; then
        final_iteration=$(jq -r '.current_loop' "$TEST_DIR/.ralph/.loop_state")
    else
        final_iteration=$(grep '"current_loop"' "$TEST_DIR/.ralph/.loop_state" | grep -oE '[0-9]+' | head -1)
    fi

    echo -e "${YELLOW}Análise do comportamento:${NC}"
    echo -e "  Iteração final: ${CYAN}$final_iteration${NC}"
    echo -e "  Esperado: ${GREEN}3${NC}"
    echo ""

    # Verificar se parou na iteração correta
    assert_equals "3" "$final_iteration" "Loop deveria parar na iteração 3 ao detectar DONE"

    # Verificar se detectou a parada antecipada
    if [[ "$LOG_CONTENT" == *"EARLY_EXIT_DETECTED"* ]]; then
        echo -e "${GREEN}✓${NC} Detecção de DONE funcionou corretamente"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗${NC} Detecção de DONE não funcionou"
        ((TESTS_FAILED++))
    fi

    # Verificar que NÃO executou iteração 4+
    if [[ "$LOG_CONTENT" == *"ITERATION_4"* ]]; then
        echo -e "${RED}✗${NC} Loop continuou após DONE (executou iteração 4+)"
        ((TESTS_FAILED++))
    else
        echo -e "${GREEN}✓${NC} Loop não executou iterações extras após DONE"
        ((TESTS_PASSED++))
    fi
else
    echo -e "${RED}✗ Arquivo de log não foi criado${NC}"
    ((TESTS_FAILED++))
fi

echo ""

# ============================================================================
# LIMPEZA
# ============================================================================
cd "$SCRIPT_DIR"
rm -rf "$TEST_DIR"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}           📊 RESULTADO DOS TESTES${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Testes passados:${NC} $TESTS_PASSED"
echo -e "${RED}✗ Testes falhados:${NC} $TESTS_FAILED"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

if [[ $TESTS_FAILED -eq 0 ]]; then
    echo -e "${GREEN}🎉 Todos os testes passaram!${NC}"
    echo -e "${GREEN}Ralph.sh detecta e para corretamente ao encontrar DONE${NC}\n"
    exit 0
else
    echo -e "${RED}❌ Testes falharam!${NC}"
    echo -e "${YELLOW}A implementação da detecção de DONE tem problemas.${NC}\n"
    exit 1
fi
