#!/bin/bash
# tests/test_early_exit.sh - Testes para detecção de conclusão de tarefas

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
echo -e "${BLUE}    🧪 TESTES - Detecção de <promise>DONE</promise>${NC}"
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
        echo -e "  ${YELLOW}No texto:${NC} ${haystack:0:100}..."
        ((TESTS_FAILED++))
        return 1
    fi
}

# ============================================================================
# TESTE 1: should_stop_loop detecta <promise>DONE</promise>
# ============================================================================
echo -e "${CYAN}Teste 1: should_stop_loop() com tag DONE${NC}"

claude_output='Esta é uma resposta do Claude
<promise>DONE</promise>
Todas as tarefas foram concluídas'

result=$(should_stop_loop "$claude_output")
assert_equals "true" "$result" "Deve retornar true quando encontrar <promise>DONE</promise>"
echo ""

# ============================================================================
# TESTE 2: should_stop_loop não detecta quando tag está ausente
# ============================================================================
echo -e "${CYAN}Teste 2: should_stop_loop() sem tag DONE${NC}"

claude_output='Esta é uma resposta normal do Claude
Tarefa em andamento...'

result=$(should_stop_loop "$claude_output")
assert_equals "false" "$result" "Deve retornar false quando não houver tag DONE"
echo ""

# ============================================================================
# TESTE 3: should_stop_loop com variações de formatação
# ============================================================================
echo -e "${CYAN}Teste 3: should_stop_loop() com variações de formatação${NC}"

# Tag com espaços
claude_output='<promise> DONE </promise>'
result=$(should_stop_loop "$claude_output")
assert_equals "false" "$result" "Não deve detectar tag com espaços extras"

# Tag em maiúsculas diferentes
claude_output='<PROMISE>DONE</PROMISE>'
result=$(should_stop_loop "$claude_output")
assert_equals "false" "$result" "Não deve detectar tag com case diferente"

# Tag correta
claude_output='<promise>DONE</promise>'
result=$(should_stop_loop "$claude_output")
assert_equals "true" "$result" "Deve detectar tag exata"
echo ""

# ============================================================================
# TESTE 4: should_stop_loop com múltiplas linhas
# ============================================================================
echo -e "${CYAN}Teste 4: should_stop_loop() com output multilinha${NC}"

claude_output='Linha 1
Linha 2
<promise>DONE</promise>
Linha 4'

result=$(should_stop_loop "$claude_output")
assert_equals "true" "$result" "Deve detectar tag em output multilinha"
echo ""

# ============================================================================
# TESTE 5: should_stop_loop com string vazia
# ============================================================================
echo -e "${CYAN}Teste 5: should_stop_loop() com string vazia${NC}"

claude_output=''
result=$(should_stop_loop "$claude_output")
assert_equals "false" "$result" "Deve retornar false para string vazia"
echo ""

# ============================================================================
# TESTE 6: Simulação de loop completo com parada antecipada
# ============================================================================
echo -e "${CYAN}Teste 6: Loop completo com parada antecipada${NC}"

# Criar script de teste que simula ralph.sh com detecção de DONE
cat > "$TEST_DIR/ralph_early_exit_test.sh" << 'EOFSCRIPT'
#!/bin/bash
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"
source "ralph-lib/loop_control.sh"

MAX_ITERATIONS=10
RALPH_DIR=".ralph"
STATE_FILE="$RALPH_DIR/.loop_state"

mkdir -p "$RALPH_DIR"

CHOSEN_MODEL="test-model"
init_loop_state

LOOP_NUM=1
STOPPED_EARLY=false

while [[ $LOOP_NUM -le $MAX_ITERATIONS ]]; do
    save_loop_state "$LOOP_NUM"

    # Simular saída do Claude
    # Na iteração 3, retorna DONE
    if [[ $LOOP_NUM -eq 3 ]]; then
        claude_output="Tarefa concluída\n<promise>DONE</promise>\nTodas as tarefas foram completadas"
    else
        claude_output="Trabalhando na tarefa $LOOP_NUM"
    fi

    # Verificar se deve parar
    if [[ $(should_stop_loop "$claude_output") == "true" ]]; then
        echo "DETECTED_DONE_AT_ITERATION_$LOOP_NUM"
        STOPPED_EARLY=true
        break
    fi

    ((LOOP_NUM++))
done

if [[ $STOPPED_EARLY == "true" ]]; then
    echo "LOOP_STOPPED_EARLY"
else
    echo "LOOP_COMPLETED_FULL"
fi
EOFSCRIPT

chmod +x "$TEST_DIR/ralph_early_exit_test.sh"

# Copiar biblioteca para o diretório de teste
mkdir -p "$TEST_DIR/ralph-lib"
cp "$SCRIPT_DIR/ralph-lib/loop_control.sh" "$TEST_DIR/ralph-lib/"

cd "$TEST_DIR"
TEST_OUTPUT=$(./ralph_early_exit_test.sh 2>&1)

assert_contains "$TEST_OUTPUT" "DETECTED_DONE_AT_ITERATION_3" "Deve detectar DONE na iteração 3"
assert_contains "$TEST_OUTPUT" "LOOP_STOPPED_EARLY" "Loop deve parar antecipadamente"

# Verificar estado final
if command -v jq &>/dev/null; then
    final_loop=$(jq -r '.current_loop' "$TEST_DIR/.ralph/.loop_state")
    assert_equals "3" "$final_loop" "Loop deve parar na iteração 3, não 10"
fi

echo ""

# ============================================================================
# TESTE 7: Loop continua sem tag DONE
# ============================================================================
echo -e "${CYAN}Teste 7: Loop completo sem parada antecipada${NC}"

rm -rf "$TEST_DIR/.ralph"

cat > "$TEST_DIR/ralph_full_loop_test.sh" << 'EOFSCRIPT'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"
source "ralph-lib/loop_control.sh"

MAX_ITERATIONS=5
RALPH_DIR=".ralph"
STATE_FILE="$RALPH_DIR/.loop_state"

mkdir -p "$RALPH_DIR"

CHOSEN_MODEL="test-model"
init_loop_state

LOOP_NUM=1

while [[ $LOOP_NUM -le $MAX_ITERATIONS ]]; do
    save_loop_state "$LOOP_NUM"

    # Simular saída sem DONE
    claude_output="Trabalhando na tarefa $LOOP_NUM"

    if [[ $(should_stop_loop "$claude_output") == "true" ]]; then
        echo "STOPPED_EARLY"
        break
    fi

    ((LOOP_NUM++))
done

echo "COMPLETED_$((LOOP_NUM-1))_ITERATIONS"
EOFSCRIPT

chmod +x "$TEST_DIR/ralph_full_loop_test.sh"

cd "$TEST_DIR"
TEST_OUTPUT=$(./ralph_full_loop_test.sh 2>&1)

assert_contains "$TEST_OUTPUT" "COMPLETED_5_ITERATIONS" "Deve completar todas as 5 iterações"

if command -v jq &>/dev/null; then
    final_loop=$(jq -r '.current_loop' "$TEST_DIR/.ralph/.loop_state")
    assert_equals "5" "$final_loop" "Loop deve completar todas as iterações"
fi

echo ""

# ============================================================================
# LIMPEZA E RESULTADO FINAL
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
    echo -e "${GREEN}🎉 Todos os testes passaram!${NC}\n"
    exit 0
else
    echo -e "${RED}❌ Alguns testes falharam${NC}\n"
    exit 1
fi
