#!/bin/bash
# tests/test_integration.sh - Teste de integração do ralph-loop completo

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Criar diretório temporário para testes
TEST_PROJECT_DIR=$(mktemp -d)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}    🧪 TESTE DE INTEGRAÇÃO - Ralph Loop Completo${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

echo -e "${CYAN}Diretório de teste:${NC} $TEST_PROJECT_DIR\n"

# ============================================================================
# SETUP: Criar estrutura mínima de projeto
# ============================================================================
echo -e "${YELLOW}📦 Preparando ambiente de teste...${NC}"

# Copiar biblioteca
mkdir -p "$TEST_PROJECT_DIR/ralph-lib"
cp "$SCRIPT_DIR/ralph-lib/loop_control.sh" "$TEST_PROJECT_DIR/ralph-lib/"

# Criar arquivos necessários
cat > "$TEST_PROJECT_DIR/SPEC.md" << 'EOF'
# Especificação do Projeto de Teste
Este é um projeto de teste para validar o ralph-loop.
EOF

cat > "$TEST_PROJECT_DIR/IMPLEMENTATION_PLAN" << 'EOF'
# Plano de Implementação
1. Executar testes
2. Validar resultados
EOF

cat > "$TEST_PROJECT_DIR/TASKS.md" << 'EOF'
# Tasks de Teste
- [ ] Tarefa 1
- [ ] Tarefa 2
EOF

touch "$TEST_PROJECT_DIR/CONTEXT_TASK.md"

# Criar mock do RALPH.md e AGENTS.md (simular constituição)
mkdir -p "$TEST_PROJECT_DIR/../constitution"
cat > "$TEST_PROJECT_DIR/../constitution/RALPH.md" << 'EOF'
# RALPH - Agente de Teste
Você é um agente de teste.
EOF

cat > "$TEST_PROJECT_DIR/../constitution/AGENTS.md" << 'EOF'
# AGENTS - Diretrizes de Teste
Diretrizes arquiteturais de teste.
EOF

echo -e "${GREEN}✓ Ambiente preparado${NC}\n"

# ============================================================================
# TESTE 1: Execução com 3 iterações
# ============================================================================
echo -e "${CYAN}Teste 1: Loop com 3 iterações${NC}"

cd "$TEST_PROJECT_DIR"

# Criar script de teste que simula o ralph.sh mas com Claude mockado
cat > "$TEST_PROJECT_DIR/ralph_test.sh" << 'EOFSCRIPT'
#!/bin/bash
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/ralph-lib/loop_control.sh"

MAX_ITERATIONS=3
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
TOOL_CMD="claude"

# Inicializar estado
init_loop_state

CONTEXT_FILE="CONTEXT_TASK.md"
[[ ! -f "$CONTEXT_FILE" ]] && touch "$CONTEXT_FILE"

LOOP_NUM=1

echo -e "${BLUE}Iniciando loop de teste com $MAX_ITERATIONS iterações${NC}\n"

while [[ $LOOP_NUM -le $MAX_ITERATIONS ]]; do
    echo -e "${CYAN}═══ Iteração $LOOP_NUM/$MAX_ITERATIONS ═══${NC}"

    # Salvar estado atual
    save_loop_state "$LOOP_NUM"

    # Simular execução do Claude (sem chamar API de verdade)
    echo "Executando simulação da iteração $LOOP_NUM..."
    sleep 0.5  # Simular trabalho

    exit_code=0

    if [[ $exit_code -ne 0 ]]; then
        echo -e "${RED}Erro na iteração $LOOP_NUM${NC}"
    else
        echo -e "${GREEN}✓ Iteração $LOOP_NUM concluída${NC}"
    fi

    ((LOOP_NUM++))
    echo ""
done

echo -e "${GREEN}🎉 Loop concluído!${NC}\n"
show_loop_summary
EOFSCRIPT

chmod +x "$TEST_PROJECT_DIR/ralph_test.sh"

# Executar teste
TEST_OUTPUT=$("$TEST_PROJECT_DIR/ralph_test.sh" 2>&1)
TEST_EXIT_CODE=$?

echo "$TEST_OUTPUT"

if [[ $TEST_EXIT_CODE -eq 0 ]]; then
    echo -e "${GREEN}✓ Loop executou sem erros${NC}"
else
    echo -e "${RED}✗ Loop falhou com exit code $TEST_EXIT_CODE${NC}"
fi

# Verificar estado final
if [[ -f "$TEST_PROJECT_DIR/.ralph/.loop_state" ]]; then
    echo -e "${GREEN}✓ Arquivo de estado foi criado${NC}"

    if command -v jq &>/dev/null; then
        final_loop=$(jq -r '.current_loop' "$TEST_PROJECT_DIR/.ralph/.loop_state")
        if [[ "$final_loop" == "3" ]]; then
            echo -e "${GREEN}✓ Loop executou 3 iterações conforme esperado${NC}"
        else
            echo -e "${RED}✗ Loop deveria ter executado 3 iterações, mas executou $final_loop${NC}"
        fi
    fi
else
    echo -e "${RED}✗ Arquivo de estado não foi criado${NC}"
fi

echo ""

# ============================================================================
# TESTE 2: Interrupção com Ctrl+C (simulado)
# ============================================================================
echo -e "${CYAN}Teste 2: Interrupção simulada${NC}"

# Criar script que simula interrupção na segunda iteração
cat > "$TEST_PROJECT_DIR/ralph_interrupt_test.sh" << 'EOFSCRIPT'
#!/bin/bash
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/ralph-lib/loop_control.sh"

MAX_ITERATIONS=10
RALPH_DIR=".ralph"
STATE_FILE="$RALPH_DIR/.loop_state"

mkdir -p "$RALPH_DIR"

cleanup_on_exit() {
    current_loop=$(get_current_loop)
    echo -e "\n${YELLOW}Loop interrompido na iteração $current_loop${NC}"
    show_loop_summary
    exit 0
}

trap cleanup_on_exit INT TERM

CHOSEN_MODEL="test-model"
init_loop_state

LOOP_NUM=1

while [[ $LOOP_NUM -le $MAX_ITERATIONS ]]; do
    save_loop_state "$LOOP_NUM"
    echo "Iteração $LOOP_NUM"

    # Simular interrupção na iteração 2
    if [[ $LOOP_NUM -eq 2 ]]; then
        kill -INT $$
        exit 0
    fi

    ((LOOP_NUM++))
done
EOFSCRIPT

chmod +x "$TEST_PROJECT_DIR/ralph_interrupt_test.sh"

rm -rf "$TEST_PROJECT_DIR/.ralph"
INTERRUPT_OUTPUT=$("$TEST_PROJECT_DIR/ralph_interrupt_test.sh" 2>&1)

echo "$INTERRUPT_OUTPUT"

if [[ "$INTERRUPT_OUTPUT" == *"interrompido"* ]]; then
    echo -e "${GREEN}✓ Mensagem de interrupção foi exibida${NC}"
else
    echo -e "${RED}✗ Mensagem de interrupção não foi exibida${NC}"
fi

if [[ "$INTERRUPT_OUTPUT" == *"RESUMO"* ]]; then
    echo -e "${GREEN}✓ Resumo foi exibido após interrupção${NC}"
else
    echo -e "${RED}✗ Resumo não foi exibido${NC}"
fi

echo ""

# ============================================================================
# TESTE 3: Persistência entre execuções
# ============================================================================
echo -e "${CYAN}Teste 3: Persistência de estado${NC}"

rm -rf "$TEST_PROJECT_DIR/.ralph"

# Primeira execução - 2 iterações
cat > "$TEST_PROJECT_DIR/ralph_persistence_test1.sh" << 'EOFSCRIPT'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/ralph-lib/loop_control.sh"
RALPH_DIR=".ralph"; STATE_FILE="$RALPH_DIR/.loop_state"; mkdir -p "$RALPH_DIR"
MAX_ITERATIONS=5; CHOSEN_MODEL="test-model"
init_loop_state
save_loop_state 2
echo "Primeira execução: salvou iteração 2"
EOFSCRIPT

chmod +x "$TEST_PROJECT_DIR/ralph_persistence_test1.sh"
"$TEST_PROJECT_DIR/ralph_persistence_test1.sh"

# Segunda execução - ler estado
cat > "$TEST_PROJECT_DIR/ralph_persistence_test2.sh" << 'EOFSCRIPT'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/ralph-lib/loop_control.sh"
RALPH_DIR=".ralph"; STATE_FILE="$RALPH_DIR/.loop_state"
current=$(get_current_loop)
echo "Segunda execução: leu iteração $current"
EOFSCRIPT

chmod +x "$TEST_PROJECT_DIR/ralph_persistence_test2.sh"
PERSISTENCE_OUTPUT=$("$TEST_PROJECT_DIR/ralph_persistence_test2.sh")

echo "$PERSISTENCE_OUTPUT"

if [[ "$PERSISTENCE_OUTPUT" == *"iteração 2"* ]]; then
    echo -e "${GREEN}✓ Estado persistiu entre execuções${NC}"
else
    echo -e "${RED}✗ Estado não persistiu${NC}"
fi

echo ""

# ============================================================================
# LIMPEZA
# ============================================================================
cd "$SCRIPT_DIR"
rm -rf "$TEST_PROJECT_DIR"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}🎉 Testes de integração concluídos!${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"
