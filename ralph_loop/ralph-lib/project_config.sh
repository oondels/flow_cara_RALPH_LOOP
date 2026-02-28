#!/bin/bash
# ralph-lib/project_config.sh - Gerenciamento de configuração do projeto

if grep -q $'\r' "$0" 2>/dev/null; then sed -i 's/\r$//' "$0" 2>/dev/null || true; exec "$0" "$@"; fi

CONFIG_FILE=".ralphrc"

# Criar configuração padrão
# Retorna: caminho do arquivo de configuração criado
init_project_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        cat > "$CONFIG_FILE" <<'EOF'
{
    "last_config": {
        "project_files_dir": ".",
        "allowed_directories": ["src/", "tests/", "docs/"]
    }
}
EOF
    fi
}

# Ler valor da configuração
# Parâmetros: $1 = chave (project_files_dir, allowed_directories)
# Retorna: valor da configuração ou string vazia
get_config_value() {
    local key=$1

    if [[ ! -f "$CONFIG_FILE" ]]; then
        echo ""
        return
    fi

    if command -v jq &>/dev/null; then
        if [[ "$key" == "allowed_directories" ]]; then
            # Para arrays, retorna como string separada por vírgula
            jq -r ".last_config.$key | join(\",\")" "$CONFIG_FILE" 2>/dev/null || echo ""
        else
            jq -r ".last_config.$key // \"\"" "$CONFIG_FILE" 2>/dev/null || echo ""
        fi
    else
        # Fallback: grep + sed
        if [[ "$key" == "allowed_directories" ]]; then
            grep "\"$key\"" "$CONFIG_FILE" | sed -E 's/.*\[(.*)\].*/\1/' | tr -d '"' || echo ""
        else
            grep "\"$key\"" "$CONFIG_FILE" | sed -E 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/' || echo ""
        fi
    fi
}

# Salvar configuração
# Parâmetros: $1 = spec_path, $2 = plan_path, $3 = tasks_path, $4 = allowed_dirs (string separada por vírgula)
save_project_config() {
    local spec_path=$1
    local plan_path=$2
    local tasks_path=$3
    local allowed_dirs=$4

    # Converter string separada por vírgula em array JSON
    local dirs_array=""
    if command -v jq &>/dev/null; then
        # Usa jq para criar array JSON corretamente
        dirs_array=$(echo "$allowed_dirs" | jq -R 'split(",") | map(. + (if endswith("/") then "" else "/" end))')
    else
        # Fallback: criar array manualmente (adiciona "/" no final se não tiver)
        dirs_array="["
        IFS=',' read -ra DIRS <<< "$allowed_dirs"
        for i in "${!DIRS[@]}"; do
            local dir="${DIRS[$i]}"
            # Remover espaços em branco
            dir=$(echo "$dir" | xargs)
            # Adicionar "/" no final se não tiver
            [[ "$dir" != */ ]] && dir="$dir/"
            [[ $i -gt 0 ]] && dirs_array+=", "
            dirs_array+="\"$dir\""
        done
        dirs_array+="]"
    fi

    cat > "$CONFIG_FILE" <<EOF
{
    "last_config": {
        "spec_path": "$spec_path",
        "implementation_plan_path": "$plan_path",
        "tasks_path": "$tasks_path",
        "allowed_directories": $dirs_array
    }
}
EOF
}

# Prompt interativo para configuração
# Retorna: exporta variáveis PROJECT_FILES_DIR, ALLOWED_DIRS
prompt_project_config() {
    echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   Configuração de Arquivos do Projeto  ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════╝${NC}\n"

    # Mostrar diretório de trabalho atual
    echo -e "${BLUE}📂 Diretório de trabalho:${NC} ${GREEN}$(pwd)${NC}"
    echo -e "${YELLOW}💡 Use caminhos relativos a partir deste diretório${NC}\n"

    # Carregar valores anteriores
    init_project_config
    local prev_spec=$(get_config_value "spec_path")
    local prev_plan=$(get_config_value "implementation_plan_path")
    local prev_tasks=$(get_config_value "tasks_path")
    local prev_dirs=$(get_config_value "allowed_directories")

    # Mostrar configuração anterior se existir
    if [[ -n "$prev_spec" && -n "$prev_plan" && -n "$prev_tasks" ]]; then
        echo -e "${GREEN}📋 Configuração anterior encontrada:${NC}"
        echo -e "   ${CYAN}SPEC:${NC} $prev_spec"
        echo -e "   ${CYAN}PLAN:${NC} $prev_plan"
        echo -e "   ${CYAN}TASKS:${NC} $prev_tasks"
        echo -e "   ${CYAN}DIRS:${NC} $prev_dirs"
        echo ""
        read -p "Usar esta configuração? (s/N): " use_previous
        if [[ "$use_previous" =~ ^[Ss]$ ]]; then
            # Extrair diretório base dos paths anteriores
            PROJECT_FILES_DIR=$(dirname "$prev_spec")
            [[ "$PROJECT_FILES_DIR" == "." ]] && PROJECT_FILES_DIR="."
            ALLOWED_DIRS="$prev_dirs"
            export PROJECT_FILES_DIR ALLOWED_DIRS
            echo -e "${GREEN}✓ Usando configuração anterior${NC}\n"
            return
        fi
        echo ""
    fi

    # Defaults se não houver configuração anterior
    local default_project_dir="."
    local default_dirs="src/,tests/,docs/"
    [[ -n "$prev_dirs" ]] && default_dirs="$prev_dirs"

    # Prompt para pasta de arquivos do projeto
    echo -e "${CYAN}📋 Arquivos esperados: SPEC.md, IMPLEMENTATION_PLAN, TASKS.md${NC}"
    read -p "Pasta contendo os arquivos do projeto [$default_project_dir]: " input_project_dir
    PROJECT_FILES_DIR="${input_project_dir:-$default_project_dir}"

    echo ""
    read -p "Diretórios permitidos para modificação (separados por vírgula) [$default_dirs]: " input_dirs
    ALLOWED_DIRS="${input_dirs:-$default_dirs}"

    # Exportar variáveis (configuração será salva após validação)
    export PROJECT_FILES_DIR ALLOWED_DIRS
}

# Validar se os arquivos configurados existem
# Retorna: 0 se válido, 1 se inválido (imprime erros)
validate_project_config() {
    local errors=0
    local base_dir="$PROJECT_FILES_DIR"

    # Normalizar caminho (remover ./ do início se presente)
    [[ "$base_dir" == "./" ]] && base_dir="."

    # Verificar se o diretório base existe
    if [[ "$base_dir" != "." ]] && [[ ! -d "$base_dir" ]]; then
        echo -e "${RED}❌ Diretório não encontrado: $base_dir${NC}"
        echo -e "${YELLOW}   Diretório atual: $(pwd)${NC}"
        echo -e "${YELLOW}   Pastas disponíveis:${NC}"
        ls -d */ 2>/dev/null | head -10 | while read d; do echo "     - $d"; done
        return 1
    fi

    # Construir caminhos dos arquivos
    if [[ "$base_dir" == "." ]]; then
        SPEC_PATH="SPEC.md"
        TASKS_PATH="TASKS.md"
        PLAN_PATH_BASE="IMPLEMENTATION_PLAN"
    else
        SPEC_PATH="$base_dir/SPEC.md"
        TASKS_PATH="$base_dir/TASKS.md"
        PLAN_PATH_BASE="$base_dir/IMPLEMENTATION_PLAN"
    fi

    # Validar SPEC
    if [[ ! -f "$SPEC_PATH" ]]; then
        echo -e "${RED}❌ Arquivo SPEC não encontrado: $SPEC_PATH${NC}"
        errors=1
    fi

    # Validar IMPLEMENTATION_PLAN (aceita com ou sem .md)
    if [[ -f "$PLAN_PATH_BASE" ]]; then
        PLAN_PATH="$PLAN_PATH_BASE"
    elif [[ -f "$PLAN_PATH_BASE.md" ]]; then
        PLAN_PATH="$PLAN_PATH_BASE.md"
    else
        echo -e "${RED}❌ Arquivo IMPLEMENTATION PLAN não encontrado: $PLAN_PATH_BASE (ou .md)${NC}"
        errors=1
    fi

    # Validar TASKS
    if [[ ! -f "$TASKS_PATH" ]]; then
        echo -e "${RED}❌ Arquivo TASKS não encontrado: $TASKS_PATH${NC}"
        errors=1
    fi

    # Se houve erros, mostrar diagnóstico
    if [[ $errors -ne 0 ]]; then
        echo ""
        echo -e "${YELLOW}📍 Diagnóstico:${NC}"
        echo -e "   Diretório atual: ${CYAN}$(pwd)${NC}"
        
        if [[ "$base_dir" != "." ]] && [[ -d "$base_dir" ]]; then
            echo -e "   Arquivos em '$base_dir/':"
            ls -la "$base_dir" 2>/dev/null | head -15 | while read line; do echo "     $line"; done
        else
            echo -e "   Arquivos no diretório atual:"
            ls -la 2>/dev/null | head -15 | while read line; do echo "     $line"; done
        fi
        
        # Verificar se estamos em um worktree
        if [[ "$(pwd)" == *".worktrees"* ]]; then
            echo ""
            echo -e "${YELLOW}⚠️  Você está em um worktree Git.${NC}"
            echo -e "${YELLOW}   Se a pasta foi criada recentemente, ela pode não existir aqui.${NC}"
            echo -e "${YELLOW}   Considere usar o repositório principal ou commitar as mudanças.${NC}"
        fi
    fi

    # Exportar variáveis para uso posterior
    export SPEC_PATH PLAN_PATH TASKS_PATH

    return $errors
}

# Exportar funções
export -f init_project_config
export -f get_config_value
export -f save_project_config
export -f prompt_project_config
export -f validate_project_config
