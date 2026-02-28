#!/bin/bash
# tests/test_lib_compliance.sh - Valida se código segue as leis do coding-principles.md
#
# Este teste pode ser usado de duas formas:
# 1. Standalone: Executa validações em código de exemplo para testar o validador
# 2. Integração: Valida código gerado pelo Ralph Loop após uma iteração

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONSTITUTION_DIR="$(dirname "$SCRIPT_DIR")"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}    🧪 TESTE DE CONFORMIDADE COM CODING-PRINCIPLES${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# ============================================================================
# FUNÇÕES DE VALIDAÇÃO (baseadas em lib/coding-principles.md)
# ============================================================================

# Detecta uso de classes para lógica de negócio (TypeScript/JavaScript)
check_no_class_js() {
    local file="$1"
    local violations=()

    # Detecta declarações de classe (exceto em node_modules, .d.ts)
    if [[ "$file" != *"node_modules"* && "$file" != *".d.ts" ]]; then
        # Padrão: class ClassName { ou class ClassName extends
        if grep -qE '^\s*(export\s+)?(default\s+)?class\s+[A-Z]' "$file" 2>/dev/null; then
            violations+=("Classe detectada em: $file")
        fi
    fi

    if [[ ${#violations[@]} -gt 0 ]]; then
        echo "${violations[*]}"
        return 1
    fi
    return 0
}

# Detecta uso de classes em Python
check_no_class_py() {
    local file="$1"
    local violations=()

    # Detecta declarações de classe (exceto dataclass, Protocol, ABC, Exception)
    if grep -qE '^\s*class\s+[A-Z][a-zA-Z0-9_]*\s*(\(|:)' "$file" 2>/dev/null; then
        # Verificar se é uma classe permitida (dataclass, Exception, Protocol, ABC)
        local class_lines=$(grep -nE '^\s*class\s+[A-Z][a-zA-Z0-9_]*' "$file" 2>/dev/null)
        while IFS= read -r line; do
            line_num=$(echo "$line" | cut -d: -f1)
            # Verificar linha anterior por @dataclass
            prev_line=$((line_num - 1))
            prev_content=$(sed -n "${prev_line}p" "$file" 2>/dev/null)

            # Se não é dataclass e não é Exception/Protocol/ABC
            if [[ "$prev_content" != *"@dataclass"* && "$prev_content" != *"@dataclasses"* ]]; then
                if [[ "$line" != *"Exception"* && "$line" != *"Protocol"* && "$line" != *"ABC"* ]]; then
                    violations+=("Classe não permitida na linha $line_num: $file")
                fi
            fi
        done <<< "$class_lines"
    fi

    if [[ ${#violations[@]} -gt 0 ]]; then
        echo "${violations[*]}"
        return 1
    fi
    return 0
}

# Detecta loops imperativos (for, while, forEach)
check_no_loops_js() {
    local file="$1"
    local violations=()

    # for loop tradicional
    if grep -qE '^\s*for\s*\(' "$file" 2>/dev/null; then
        violations+=("Loop 'for' detectado")
    fi

    # while loop
    if grep -qE '^\s*while\s*\(' "$file" 2>/dev/null; then
        violations+=("Loop 'while' detectado")
    fi

    # forEach (exceto em comentários)
    if grep -qE '\.forEach\s*\(' "$file" 2>/dev/null; then
        violations+=("'forEach' detectado - use map/filter/reduce")
    fi

    if [[ ${#violations[@]} -gt 0 ]]; then
        echo "${violations[*]} em $file"
        return 1
    fi
    return 0
}

# Detecta uso de else (deve usar early return)
check_no_else() {
    local file="$1"

    # Detecta else (mas não else if que é aceitável em alguns casos)
    if grep -qE '^\s*\}\s*else\s*\{' "$file" 2>/dev/null; then
        echo "'else' detectado em $file - use early return"
        return 1
    fi

    # Python: else sem elif
    if [[ "$file" == *".py" ]]; then
        if grep -qE '^\s*else\s*:' "$file" 2>/dev/null; then
            echo "'else' detectado em $file - use early return"
            return 1
        fi
    fi

    return 0
}

# Detecta switch/case
check_no_switch() {
    local file="$1"

    if grep -qE '^\s*switch\s*\(' "$file" 2>/dev/null; then
        echo "'switch' detectado em $file - use object literal dispatch"
        return 1
    fi

    # Python: match/case (Python 3.10+)
    if [[ "$file" == *".py" ]]; then
        if grep -qE '^\s*match\s+' "$file" 2>/dev/null; then
            echo "'match' detectado em $file - use dictionary dispatch"
            return 1
        fi
    fi

    return 0
}

# Detecta mutação direta (push, pop, splice, etc.)
check_no_mutation_js() {
    local file="$1"
    local violations=()

    # Métodos de mutação em arrays
    local mutation_methods=("\.push\(" "\.pop\(" "\.shift\(" "\.unshift\(" "\.splice\(" "\.sort\(" "\.reverse\(")

    for method in "${mutation_methods[@]}"; do
        if grep -qE "$method" "$file" 2>/dev/null; then
            violations+=("Mutação detectada: $method")
        fi
    done

    if [[ ${#violations[@]} -gt 0 ]]; then
        echo "${violations[*]} em $file"
        return 1
    fi
    return 0
}

# Detecta DTOs/Models vazios (arquivos só com interface/type sem lógica)
check_no_anemic_dto_js() {
    local file="$1"

    # Se o arquivo só tem interfaces/types e nenhuma função
    if [[ "$file" == *"dto"* || "$file" == *"model"* || "$file" == *"types"* ]]; then
        # Verificar se tem alguma função
        if ! grep -qE '(function|const\s+\w+\s*=.*=>|export\s+(async\s+)?function)' "$file" 2>/dev/null; then
            # Se não tem função, verificar se tem apenas interfaces
            if grep -qE '^\s*(export\s+)?(interface|type)\s+' "$file" 2>/dev/null; then
                echo "DTO anêmico detectado em $file - adicione validação ou use tipos inline"
                return 1
            fi
        fi
    fi

    return 0
}

# ============================================================================
# FUNÇÃO PRINCIPAL DE VALIDAÇÃO
# ============================================================================
validate_file() {
    local file="$1"
    local errors=()
    local result

    # Determinar tipo de arquivo
    if [[ "$file" == *".ts" || "$file" == *".js" || "$file" == *".tsx" || "$file" == *".jsx" ]]; then
        # JavaScript/TypeScript
        result=$(check_no_class_js "$file")
        [[ $? -ne 0 ]] && errors+=("$result")

        result=$(check_no_loops_js "$file")
        [[ $? -ne 0 ]] && errors+=("$result")

        result=$(check_no_else "$file")
        [[ $? -ne 0 ]] && errors+=("$result")

        result=$(check_no_switch "$file")
        [[ $? -ne 0 ]] && errors+=("$result")

        result=$(check_no_mutation_js "$file")
        [[ $? -ne 0 ]] && errors+=("$result")

        result=$(check_no_anemic_dto_js "$file")
        [[ $? -ne 0 ]] && errors+=("$result")

    elif [[ "$file" == *".py" ]]; then
        # Python
        result=$(check_no_class_py "$file")
        [[ $? -ne 0 ]] && errors+=("$result")

        result=$(check_no_else "$file")
        [[ $? -ne 0 ]] && errors+=("$result")

        result=$(check_no_switch "$file")
        [[ $? -ne 0 ]] && errors+=("$result")
    fi

    if [[ ${#errors[@]} -gt 0 ]]; then
        for error in "${errors[@]}"; do
            echo -e "${RED}  ✗ $error${NC}"
        done
        return 1
    fi

    return 0
}

# ============================================================================
# TAREFA DE EXEMPLO PARA TESTES
# ============================================================================
# Esta é uma tarefa real que o Ralph Loop deve processar corretamente
SAMPLE_TASK='* [ ] **Category:** Backend | **Description:** Implementar `functions/repositories/faciliter/faciliter.geospatial.repository.js` com a query de busca por raio de 100km. | **Validation:** Executar query com coordenadas de SP e validar se a distância retornada é coerente. | **Passes:** false'

echo -e "${YELLOW}Tarefa de exemplo para testes:${NC}"
echo -e "${CYAN}$SAMPLE_TASK${NC}\n"

# ============================================================================
# TESTE 1: Verificar se AGENTS.md é incluído no prompt
# ============================================================================
echo -e "${CYAN}Teste 1: Verificação de inclusão do AGENTS.md no ralph.sh${NC}"
((TOTAL_TESTS++))

if grep -q 'AGENTS.md' "$CONSTITUTION_DIR/ralph_core.sh" 2>/dev/null; then
    echo -e "${GREEN}✓ ralph.sh referencia AGENTS.md${NC}"
    ((PASSED_TESTS++))
else
    echo -e "${RED}✗ ralph.sh não referencia AGENTS.md${NC}"
    ((FAILED_TESTS++))
fi

echo ""

# ============================================================================
# TESTE 2: Verificar se RALPH.md instrui a consultar AGENTS.md
# ============================================================================
echo -e "${CYAN}Teste 2: RALPH.md instrui consulta às diretrizes${NC}"
((TOTAL_TESTS++))

if grep -qE '(AGENTS GUIDELINES|Índice de Diretrizes|GATILHOS DE LEITURA)' "$CONSTITUTION_DIR/RALPH.md" 2>/dev/null; then
    echo -e "${GREEN}✓ RALPH.md instrui consulta às diretrizes${NC}"
    ((PASSED_TESTS++))
else
    echo -e "${RED}✗ RALPH.md não instrui consulta às diretrizes${NC}"
    ((FAILED_TESTS++))
fi

echo ""

# ============================================================================
# TESTE 3: Gatilho de coding-principles.md acionado para tarefa de repositório
# ============================================================================
echo -e "${CYAN}Teste 3: Gatilho de coding-principles.md contém 'Repositórios'${NC}"
((TOTAL_TESTS++))

# A tarefa menciona "repositories" - o gatilho de coding-principles deve mencionar "Repositórios"
if grep -A4 'Coding Principles' "$CONSTITUTION_DIR/AGENTS.md" | grep -qiE 'reposit'; then
    echo -e "${GREEN}✓ Gatilho de coding-principles.md menciona 'Repositórios'${NC}"
    ((PASSED_TESTS++))
else
    echo -e "${RED}✗ Gatilho de coding-principles.md NÃO menciona 'Repositórios'${NC}"
    echo -e "${RED}  A tarefa 'Implementar repository.js' não acionaria coding-principles.md${NC}"
    ((FAILED_TESTS++))
fi

echo ""

# ============================================================================
# TESTE 4: Gatilho de coding-principles.md acionado para arquivos .js
# ============================================================================
echo -e "${CYAN}Teste 4: Gatilho de coding-principles.md contém '.js'${NC}"
((TOTAL_TESTS++))

# A tarefa menciona "repository.js" - o gatilho deve mencionar ".js"
if grep -A4 'Coding Principles' "$CONSTITUTION_DIR/AGENTS.md" | grep -qE '\.js'; then
    echo -e "${GREEN}✓ Gatilho de coding-principles.md menciona '.js'${NC}"
    ((PASSED_TESTS++))
else
    echo -e "${RED}✗ Gatilho de coding-principles.md NÃO menciona '.js'${NC}"
    echo -e "${RED}  A tarefa com arquivo '.js' não acionaria coding-principles.md${NC}"
    ((FAILED_TESTS++))
fi

echo ""

# ============================================================================
# TESTE 5: Gatilho de database-rules.md acionado para tarefa de query SQL
# ============================================================================
echo -e "${CYAN}Teste 5: Gatilho de database-rules.md contém 'Repositórios' ou 'query'${NC}"
((TOTAL_TESTS++))

# A tarefa menciona "query de busca" - database-rules deve ser acionado
if grep -A10 'Database Rules' "$CONSTITUTION_DIR/AGENTS.md" | grep -qiE '(reposit|query)'; then
    echo -e "${GREEN}✓ Gatilho de database-rules.md menciona 'Repositórios' ou 'query'${NC}"
    ((PASSED_TESTS++))
else
    echo -e "${RED}✗ Gatilho de database-rules.md NÃO menciona termos relevantes${NC}"
    ((FAILED_TESTS++))
fi

echo ""

# ============================================================================
# TESTE 6: Validador detecta código que VIOLA as regras
# ============================================================================
echo -e "${CYAN}Teste 6: Validador detecta violações (código ruim)${NC}"

# Criar arquivo temporário com código que viola as regras
TEST_DIR=$(mktemp -d)
cat > "$TEST_DIR/bad_code.ts" << 'EOF'
// Código que viola várias regras do coding-principles.md

// VIOLAÇÃO 1: Classe para lógica de negócio
export class UserService {
    private users: User[] = [];

    addUser(user: User) {
        // VIOLAÇÃO 2: Mutação direta
        this.users.push(user);
    }

    getAdults() {
        const adults = [];
        // VIOLAÇÃO 3: Loop imperativo
        for (const user of this.users) {
            // VIOLAÇÃO 4: else
            if (user.age >= 18) {
                adults.push(user);
            } else {
                console.log('Minor');
            }
        }
        return adults;
    }

    getUserType(user: User) {
        // VIOLAÇÃO 5: switch
        switch (user.role) {
            case 'admin':
                return 'Administrator';
            case 'user':
                return 'Regular User';
            default:
                return 'Unknown';
        }
    }
}
EOF

((TOTAL_TESTS++))

echo -e "${YELLOW}  Validando código com violações intencionais...${NC}"
validation_output=$(validate_file "$TEST_DIR/bad_code.ts" 2>&1)
validation_result=$?

if [[ $validation_result -ne 0 ]]; then
    echo -e "${GREEN}✓ Validador detectou violações corretamente:${NC}"
    echo "$validation_output"
    ((PASSED_TESTS++))
else
    echo -e "${RED}✗ Validador não detectou as violações${NC}"
    ((FAILED_TESTS++))
fi

echo ""

# ============================================================================
# TESTE 7: Validador ACEITA código que segue as regras
# ============================================================================
echo -e "${CYAN}Teste 7: Validador aceita código correto${NC}"

cat > "$TEST_DIR/good_code.ts" << 'EOF'
// Código que segue as regras do coding-principles.md

// Módulo com funções puras (sem classe)
import { User } from './types';

// Função pura - filtragem com filter
export const getAdults = (users: readonly User[]): User[] =>
    users.filter(user => user.age >= 18);

// Função pura - transformação com map
export const getUserNames = (users: readonly User[]): string[] =>
    users.map(user => user.name);

// Object literal dispatch (sem switch)
const roleLabels: Record<string, string> = {
    admin: 'Administrator',
    user: 'Regular User',
};

export const getUserTypeLabel = (role: string): string =>
    roleLabels[role] ?? 'Unknown';

// Early return pattern (sem else)
export const validateUser = (user: User): string | null => {
    if (!user.name) {
        return 'Name is required';
    }

    if (user.age < 0) {
        return 'Age must be positive';
    }

    return null;
};

// Imutabilidade - criar nova lista em vez de mutar
export const addUser = (users: readonly User[], newUser: User): User[] =>
    [...users, newUser];
EOF

((TOTAL_TESTS++))

echo -e "${YELLOW}  Validando código correto...${NC}"
validation_output=$(validate_file "$TEST_DIR/good_code.ts" 2>&1)
validation_result=$?

if [[ $validation_result -eq 0 ]]; then
    echo -e "${GREEN}✓ Validador aceitou código correto${NC}"
    ((PASSED_TESTS++))
else
    echo -e "${RED}✗ Validador rejeitou código correto:${NC}"
    echo "$validation_output"
    ((FAILED_TESTS++))
fi

echo ""

# ============================================================================
# TESTE 8: Validador Python
# ============================================================================
echo -e "${CYAN}Teste 8: Validador Python - detecta classes não permitidas${NC}"

cat > "$TEST_DIR/bad_code.py" << 'EOF'
# Código Python que viola as regras

class UserService:
    """Classe de negócio - PROIBIDO"""

    def __init__(self):
        self.users = []

    def add_user(self, user):
        self.users.append(user)

    def get_adults(self):
        adults = []
        for user in self.users:
            if user.age >= 18:
                adults.append(user)
            else:
                print("Minor")
        return adults
EOF

((TOTAL_TESTS++))

echo -e "${YELLOW}  Validando código Python com violações...${NC}"
validation_output=$(validate_file "$TEST_DIR/bad_code.py" 2>&1)
validation_result=$?

if [[ $validation_result -ne 0 ]]; then
    echo -e "${GREEN}✓ Validador detectou violações em Python:${NC}"
    echo "$validation_output"
    ((PASSED_TESTS++))
else
    echo -e "${RED}✗ Validador não detectou as violações em Python${NC}"
    ((FAILED_TESTS++))
fi

echo ""

# ============================================================================
# LIMPEZA
# ============================================================================
rm -rf "$TEST_DIR"

# ============================================================================
# RELATÓRIO FINAL
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}           📊 RELATÓRIO DE CONFORMIDADE${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}Total de testes:${NC}    $TOTAL_TESTS"
echo -e "${GREEN}Testes passados:${NC}   $PASSED_TESTS"
echo -e "${RED}Testes falhados:${NC}   $FAILED_TESTS"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

if [[ $FAILED_TESTS -eq 0 ]]; then
    echo -e "${GREEN}🎉 SUCESSO! Todos os testes de conformidade passaram!${NC}\n"
    exit 0
else
    echo -e "${RED}❌ FALHA! Alguns testes falharam.${NC}\n"
    exit 1
fi
