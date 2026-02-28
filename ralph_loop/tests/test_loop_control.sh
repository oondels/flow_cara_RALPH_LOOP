#!/bin/bash
# tests/test_loop_control.sh - Testes unitários para loop_control.sh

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

# Configurar ambiente de teste
export RALPH_DIR="$TEST_DIR/.ralph"
export STATE_FILE="$RALPH_DIR/.loop_state"
export MAX_ITERATIONS=10
export CHOSEN_MODEL="test-model"

# Criar diretório de teste
mkdir -p "$RALPH_DIR"

# Carregar biblioteca
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/ralph-lib/loop_control.sh"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}    🧪 TESTES UNITÁRIOS - loop_control.sh${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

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

assert_file_exists() {
    local file="$1"
    local test_name="$2"

    if [[ -f "$file" ]]; then
        echo -e "${GREEN}✓${NC} $test_name"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗${NC} $test_name"
        echo -e "  ${YELLOW}Arquivo não encontrado:${NC} $file"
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
# TESTE 1: init_loop_state cria arquivo de estado
# ============================================================================
echo -e "${CYAN}Teste 1: init_loop_state()${NC}"
rm -f "$STATE_FILE"
init_loop_state
assert_file_exists "$STATE_FILE" "Arquivo de estado deve ser criado"

# Verificar conteúdo do JSON
state_content=$(cat "$STATE_FILE")
assert_contains "$state_content" "current_loop" "Estado deve conter 'current_loop'"
assert_contains "$state_content" "max_iterations" "Estado deve conter 'max_iterations'"
assert_contains "$state_content" "started_at" "Estado deve conter 'started_at'"
assert_contains "$state_content" "test-model" "Estado deve conter o modelo configurado"
echo ""

# ============================================================================
# TESTE 2: init_loop_state não sobrescreve arquivo existente
# ============================================================================
echo -e "${CYAN}Teste 2: init_loop_state() - não sobrescrever${NC}"
echo '{"test": "data"}' > "$STATE_FILE"
init_loop_state
state_content=$(cat "$STATE_FILE")
assert_contains "$state_content" "test" "Arquivo existente não deve ser sobrescrito"
echo ""

# ============================================================================
# TESTE 3: save_loop_state atualiza contador
# ============================================================================
echo -e "${CYAN}Teste 3: save_loop_state()${NC}"
rm -f "$STATE_FILE"
init_loop_state
save_loop_state 5

if command -v jq &>/dev/null; then
    current_loop=$(jq -r '.current_loop' "$STATE_FILE")
    assert_equals "5" "$current_loop" "Loop counter deve ser 5"

    # Verificar se last_updated foi adicionado
    last_updated=$(jq -r '.last_updated' "$STATE_FILE")
    if [[ "$last_updated" != "null" && -n "$last_updated" ]]; then
        echo -e "${GREEN}✓${NC} last_updated deve ser adicionado"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗${NC} last_updated deve ser adicionado"
        ((TESTS_FAILED++))
    fi
else
    # Fallback para grep
    current_loop=$(grep '"current_loop"' "$STATE_FILE" | grep -oE '[0-9]+' | head -1)
    assert_equals "5" "$current_loop" "Loop counter deve ser 5 (fallback grep)"
fi
echo ""

# ============================================================================
# TESTE 4: get_current_loop retorna valor correto
# ============================================================================
echo -e "${CYAN}Teste 4: get_current_loop()${NC}"
rm -f "$STATE_FILE"
init_loop_state
save_loop_state 7

result=$(get_current_loop)
assert_equals "7" "$result" "get_current_loop deve retornar 7"

# Testar com arquivo inexistente
rm -f "$STATE_FILE"
result=$(get_current_loop)
assert_equals "0" "$result" "get_current_loop deve retornar 0 quando arquivo não existe"
echo ""

# ============================================================================
# TESTE 5: save_loop_state múltiplas vezes
# ============================================================================
echo -e "${CYAN}Teste 5: save_loop_state() - múltiplas iterações${NC}"
rm -f "$STATE_FILE"
init_loop_state

for i in {1..10}; do
    save_loop_state $i
done

result=$(get_current_loop)
assert_equals "10" "$result" "Após 10 saves, contador deve ser 10"
echo ""

# ============================================================================
# TESTE 6: Formato JSON válido
# ============================================================================
echo -e "${CYAN}Teste 6: Validação de formato JSON${NC}"
rm -f "$STATE_FILE"
init_loop_state
save_loop_state 3

if command -v jq &>/dev/null; then
    if jq empty "$STATE_FILE" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} JSON é válido"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗${NC} JSON é válido"
        echo -e "  ${YELLOW}JSON malformado:${NC}"
        cat "$STATE_FILE"
        ((TESTS_FAILED++))
    fi
else
    echo -e "${YELLOW}⚠${NC}  jq não instalado - pulando validação JSON"
fi
echo ""

# ============================================================================
# TESTE 7: show_loop_summary não quebra
# ============================================================================
echo -e "${CYAN}Teste 7: show_loop_summary()${NC}"
rm -f "$STATE_FILE"
init_loop_state
save_loop_state 5

# Redirecionar para capturar output
summary_output=$(show_loop_summary 2>&1)

if [[ $? -eq 0 ]]; then
    echo -e "${GREEN}✓${NC} show_loop_summary executa sem erros"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗${NC} show_loop_summary executa sem erros"
    ((TESTS_FAILED++))
fi

assert_contains "$summary_output" "RESUMO" "Summary deve conter 'RESUMO'"
echo ""

# ============================================================================
# TESTE 8: Estado persiste entre chamadas
# ============================================================================
echo -e "${CYAN}Teste 8: Persistência de estado${NC}"
rm -f "$STATE_FILE"
init_loop_state
save_loop_state 3

# Simular nova execução (re-source)
unset -f init_loop_state save_loop_state get_current_loop show_loop_summary
source "$SCRIPT_DIR/ralph-lib/loop_control.sh"

result=$(get_current_loop)
assert_equals "3" "$result" "Estado deve persistir entre execuções"
echo ""

# ============================================================================
# TESTE 9: Valores padrão corretos
# ============================================================================
echo -e "${CYAN}Teste 9: Valores padrão${NC}"
rm -f "$STATE_FILE"
unset MAX_ITERATIONS CHOSEN_MODEL
init_loop_state

state_content=$(cat "$STATE_FILE")
assert_contains "$state_content" "50" "Max iterations padrão deve ser 50"
assert_contains "$state_content" "unknown" "Modelo padrão deve ser 'unknown'"
echo ""

# ============================================================================
# LIMPEZA E RESULTADO FINAL
# ============================================================================
rm -rf "$TEST_DIR"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}           📊 RESULTADO DOS TESTES${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Testes passados:${NC} $TESTS_PASSED"
echo -e "${RED}✗ Testes falhados:${NC} $TESTS_FAILED"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

if [[ $TESTS_FAILED -eq 0 ]]; then
    echo -e "${GREEN}🎉 Todos os testes passaram!${NC}\n"
    exit 0
else
    echo -e "${RED}❌ Alguns testes falharam${NC}\n"
    exit 1
fi
