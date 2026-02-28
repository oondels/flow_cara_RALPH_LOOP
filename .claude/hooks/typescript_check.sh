#!/usr/bin/env bash
# PostToolUse: verifica sintaxe TypeScript apos Write/Edit em arquivos .ts/.tsx
# Roda npx tsc --noEmit no diretorio correto (api ou app).

# O hook recebe o caminho do arquivo editado via TOOL_INPUT
FILE_PATH=$(echo "$TOOL_INPUT" | grep -oP '"file_path"\s*:\s*"([^"]*)"' | head -1 | sed 's/.*"file_path"\s*:\s*"//;s/"$//')

# Se nao conseguiu extrair, tenta via variavel de ambiente
[ -z "$FILE_PATH" ] && FILE_PATH="$TOOL_FILE_PATH"

# Sai silenciosamente se nao for arquivo TypeScript
echo "$FILE_PATH" | grep -qE '\.(ts|tsx)$' || exit 0

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"

# Determina o subprojeto pelo caminho
if echo "$FILE_PATH" | grep -q "flow_care_api"; then
    TSCONFIG_DIR="$PROJECT_DIR/flow_care_api"
elif echo "$FILE_PATH" | grep -q "flowcare_app"; then
    TSCONFIG_DIR="$PROJECT_DIR/flowcare_app"
else
    # Arquivo TS fora dos subprojetos — pula verificacao
    exit 0
fi

# Verifica se tsconfig.json existe no subprojeto
if [ ! -f "$TSCONFIG_DIR/tsconfig.json" ]; then
    echo "[AVISO] tsconfig.json nao encontrado em $TSCONFIG_DIR — pulando verificacao TypeScript."
    exit 0
fi

# Roda tsc --noEmit para verificar erros de tipo
cd "$TSCONFIG_DIR" || exit 0
OUTPUT=$(npx tsc --noEmit 2>&1)
EXIT_CODE=$?

if [ $EXIT_CODE -ne 0 ]; then
    echo "[TYPESCRIPT] Erros encontrados:"
    echo "$OUTPUT" | head -20
    if [ "$(echo "$OUTPUT" | wc -l)" -gt 20 ]; then
        echo "... ($(echo "$OUTPUT" | wc -l) linhas no total — mostrando as primeiras 20)"
    fi
fi

exit 0
