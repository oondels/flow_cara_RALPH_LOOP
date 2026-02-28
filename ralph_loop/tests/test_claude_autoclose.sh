#!/bin/bash
# tests/test_claude_autoclose.sh - Testa comportamento do Claude com e sem --print flag

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}   🧪 TESTE: Renderização Visível do Claude${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

# Criar diretório temporário
TEST_DIR=$(mktemp -d)
cd "$TEST_DIR"

# ============================================================================
# SETUP: Criar mock do comando Claude
# ============================================================================
echo -e "${YELLOW}📦 Criando mocks...${NC}"

# Mock que simula Claude SEM --print (fica esperando input)
cat > "$TEST_DIR/mock_claude_without_print.sh" << 'EOF'
#!/bin/bash
# Simula Claude sem --print: processa input mas fica esperando mais comandos

# Verificar se --print está presente
if [[ "$*" == *"--print"* ]]; then
    echo "ERRO: Este mock não deveria receber --print"
    exit 1
fi

# Simular processamento
echo "Claude está trabalhando..."
sleep 0.2
echo "Análise concluída."

# Simular que fica esperando mais input (bloqueia indefinidamente)
# Em um cenário real, o processo ficaria bloqueado esperando /quit
echo "Aguardando próximo comando..."
sleep 10  # Simula espera - será interrompido pelo timeout do teste
EOF

# Mock que simula Claude COM --print (termina automaticamente)
cat > "$TEST_DIR/mock_claude_with_print.sh" << 'EOF'
#!/bin/bash
# Simula Claude com --print: processa input e termina automaticamente

# Verificar se --print está presente
if [[ "$*" != *"--print"* ]]; then
    echo "ERRO: Este mock precisa receber --print"
    exit 1
fi

# Simular processamento
echo "Claude está trabalhando..."
sleep 0.2
echo "Análise concluída."

# Terminar automaticamente (sem esperar /quit)
exit 0
EOF

chmod +x "$TEST_DIR/mock_claude_without_print.sh"
chmod +x "$TEST_DIR/mock_claude_with_print.sh"

echo -e "${GREEN}✓ Mocks criados${NC}\n"

# ============================================================================
# TESTE 1: Claude SEM --print (comportamento incorreto)
# ============================================================================
echo -e "${CYAN}Teste 1: Comando sem --print (deve travar)${NC}"

# Simular comando atual do ralph.sh
timeout 3 bash -c "echo 'test prompt' | $TEST_DIR/mock_claude_without_print.sh --model sonnet --dangerously-skip-permissions" > /tmp/test_output_without.txt 2>&1
EXIT_CODE_WITHOUT=$?

cat /tmp/test_output_without.txt

# Exit code 124 = timeout, 2 = nosso código de "blocked"
if [[ $EXIT_CODE_WITHOUT -eq 124 || $EXIT_CODE_WITHOUT -eq 2 ]]; then
    echo -e "${YELLOW}✓ Confirmado: Comando sem --print NÃO termina automaticamente${NC}"
    TEST1_PASSED=true
elif [[ $EXIT_CODE_WITHOUT -eq 0 ]]; then
    echo -e "${RED}✗ FALHOU: Comando deveria ter travado mas terminou normalmente${NC}"
    TEST1_PASSED=false
else
    echo -e "${RED}✗ FALHOU: Exit code inesperado: $EXIT_CODE_WITHOUT${NC}"
    TEST1_PASSED=false
fi

echo ""

# ============================================================================
# TESTE 2: Claude COM --print (comportamento correto)
# ============================================================================
echo -e "${CYAN}Teste 2: Comando com --print (deve terminar automaticamente)${NC}"

# Simular comando corrigido
timeout 3 bash -c "echo 'test prompt' | $TEST_DIR/mock_claude_with_print.sh --model sonnet --dangerously-skip-permissions --print" > /tmp/test_output_with.txt 2>&1
EXIT_CODE_WITH=$?

cat /tmp/test_output_with.txt

if [[ $EXIT_CODE_WITH -eq 0 ]]; then
    echo -e "${GREEN}✓ Confirmado: Comando com --print termina automaticamente${NC}"
    TEST2_PASSED=true
else
    echo -e "${RED}✗ FALHOU: Comando deveria ter terminado normalmente (exit 0) mas retornou $EXIT_CODE_WITH${NC}"
    TEST2_PASSED=false
fi

echo ""

# ============================================================================
# TESTE 3: Verificar que ralph.sh usa renderização visível
# ============================================================================
echo -e "${CYAN}Teste 3: Verificar renderização no ralph.sh${NC}"

RALPH_SH="$SCRIPT_DIR/../ralph.sh"

if [[ ! -f "$RALPH_SH" ]]; then
    echo -e "${RED}✗ FALHOU: ralph.sh não encontrado em $RALPH_SH${NC}"
    TEST3_PASSED=false
else
    # Procurar linha que executa o Claude
    CLAUDE_SECTION=$(sed -n '/Execução do Claude Code/,/json_renderer/p' "$SCRIPT_DIR/../ralph_core.sh")

    echo "Seção do Claude encontrada:"
    echo "$CLAUDE_SECTION" | grep -v "^[[:space:]]*#"
    echo ""

    # Verificar se usa --print com stream-json e renderer
    if echo "$CLAUDE_SECTION" | grep -q -- "--print" && \
       echo "$CLAUDE_SECTION" | grep -q -- "stream-json" && \
       echo "$CLAUDE_SECTION" | grep -q "json_renderer.sh"; then
        echo -e "${GREEN}✓ Renderização com JSON configurada (mostra ações)${NC}"
        TEST3_PASSED=true
    elif echo "$CLAUDE_SECTION" | grep -q -- "--print" && \
         ! echo "$CLAUDE_SECTION" | grep -q "json_renderer"; then
        echo -e "${YELLOW}⚠ Usando --print sem renderer (não mostra ações)${NC}"
        TEST3_PASSED=false
    elif echo "$CLAUDE_SECTION" | grep -q "/quit"; then
        echo -e "${YELLOW}⚠ Usando /quit (modo interativo)${NC}"
        echo -e "${YELLOW}Recomendado: usar --print com stream-json e renderer${NC}"
        TEST3_PASSED=false
    else
        echo -e "${RED}✗ Nenhum mecanismo de renderização encontrado${NC}"
        TEST3_PASSED=false
    fi
fi

echo ""

# ============================================================================
# Limpeza
# ============================================================================
cd "$SCRIPT_DIR"
rm -rf "$TEST_DIR"
rm -f /tmp/test_output_without.txt /tmp/test_output_with.txt

# ============================================================================
# Resultado Final
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}           📊 RESULTADO DOS TESTES${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"

if [[ "$TEST1_PASSED" == "true" ]]; then
    echo -e "${GREEN}✓ Teste 1: Comportamento sem --print validado${NC}"
else
    echo -e "${RED}✗ Teste 1: FALHOU${NC}"
fi

if [[ "$TEST2_PASSED" == "true" ]]; then
    echo -e "${GREEN}✓ Teste 2: Comportamento com --print validado${NC}"
else
    echo -e "${RED}✗ Teste 2: FALHOU${NC}"
fi

if [[ "$TEST3_PASSED" == "true" ]]; then
    echo -e "${GREEN}✓ Teste 3: Renderização visível configurada no ralph.sh${NC}"
else
    echo -e "${RED}✗ Teste 3: Renderização visível não configurada no ralph.sh${NC}"
fi

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

if [[ "$TEST1_PASSED" == "true" && "$TEST2_PASSED" == "true" && "$TEST3_PASSED" == "true" ]]; then
    echo -e "${GREEN}🎉 SUCESSO! Todos os testes passaram!${NC}\n"
    exit 0
else
    echo -e "${RED}❌ FALHA! Alguns testes falharam.${NC}\n"
    exit 1
fi
