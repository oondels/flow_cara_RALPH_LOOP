#!/bin/bash
# json_renderer.sh - Renderiza o output JSON do Claude de forma legível

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

render_claude_stream() {
    while IFS= read -r line; do
        # Verificar se é JSON válido
        if ! echo "$line" | jq empty 2>/dev/null; then
            # Não é JSON, apenas mostrar
            echo "$line"
            continue
        fi

        # Extrair tipo do evento
        event_type=$(echo "$line" | jq -r '.type // empty')

        case "$event_type" in
            "thread.started")
                thread_id=$(echo "$line" | jq -r '.thread_id // .thread.id // empty')
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                echo -e "${CYAN}🤖 Codex iniciado${NC}"
                if [[ -n "$thread_id" && "$thread_id" != "null" ]]; then
                    echo -e "${CYAN}   Thread: ${YELLOW}$thread_id${NC}"
                fi
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
                ;;

            "turn.started")
                turn_id=$(echo "$line" | jq -r '.turn_id // .turn.id // empty')
                if [[ -n "$turn_id" && "$turn_id" != "null" ]]; then
                    echo -e "${CYAN}🔄 Turno Codex iniciado: ${YELLOW}$turn_id${NC}"
                else
                    echo -e "${CYAN}🔄 Turno Codex iniciado${NC}"
                fi
                ;;

            "item.started"|"item.completed")
                item_type=$(echo "$line" | jq -r '.item.type // empty')
                item_status=$(echo "$line" | jq -r '.item.status // empty')
                if [[ "$item_type" == "command_execution" ]]; then
                    command=$(echo "$line" | jq -r '.item.command // empty')
                    echo -e "\n${YELLOW}🔧 Ferramenta: ${MAGENTA}Bash${NC}"
                    if [[ -n "$command" && "$command" != "null" ]]; then
                        echo -e "${CYAN}   💻 Comando: ${NC}$command"
                    fi
                    if [[ -n "$item_status" && "$item_status" != "null" ]]; then
                        echo -e "${CYAN}   ✅ Status:${NC} $item_status"
                    fi
                fi
                if [[ "$item_type" == "file_change" ]]; then
                    file_path=$(echo "$line" | jq -r '.item.path // empty')
                    action=$(echo "$line" | jq -r '.item.action // empty')
                    if [[ -n "$file_path" && "$file_path" != "null" ]]; then
                        echo -e "\n${YELLOW}🔧 Ferramenta: ${MAGENTA}Edit${NC}"
                        echo -e "${CYAN}   📄 Arquivo:${NC} $file_path"
                        if [[ -n "$action" && "$action" != "null" ]]; then
                            echo -e "${CYAN}   ✅ Ação:${NC} $action"
                        fi
                    fi
                fi
                if [[ "$item_type" == "agent_message" || "$item_type" == "assistant_message" || "$item_type" == "message" || "$item_type" == "reasoning" ]]; then
                    text=$(echo "$line" | jq -r '.item.text // .item.message // empty')
                    if [[ -z "$text" || "$text" == "null" ]]; then
                        text=$(echo "$line" | jq -r '.item.content[0].text // .item.content[0].content // empty')
                    fi
                    if [[ -n "$text" && "$text" != "null" ]]; then
                        label="Codex"
                        if [[ "$item_type" == "reasoning" ]]; then
                            label="Codex Reasoning"
                        fi
                        if [[ "$item_type" == "agent_message" || "$item_type" == "assistant_message" ]]; then
                            label="Codex Message"
                        fi
                        color="${GREEN}"
                        if [[ "$label" == "Gemini Reasoning" ]]; then
                            color="${BLUE}"
                        fi
                        if [[ "$label" == "Gemini Delta" ]]; then
                            color="${YELLOW}"
                        fi
                        if [[ "$label" == "Gemini Message" ]]; then
                            color="${GREEN}"
                        fi
                        echo -e "${color}💭 ${label}:${NC} $text"
                    fi
                fi
                ;;

            "message.delta"|"message.completed"|"response.output_text.delta"|"response.output_text.done")
                text=$(echo "$line" | jq -r '.delta.text // .message.content[0].text // .text // empty')
                if [[ -n "$text" && "$text" != "null" ]]; then
                    label="Codex"
                    if [[ "$event_type" == "message.delta" || "$event_type" == "response.output_text.delta" ]]; then
                    label="Codex Delta"
                    fi
                    if [[ "$event_type" == "message.completed" || "$event_type" == "response.output_text.done" ]]; then
                        label="Codex Message"
                    fi
                    color="${GREEN}"
                    if [[ "$label" == "Codex Delta" ]]; then
                        color="${YELLOW}"
                    fi
                    if [[ "$label" == "Codex Message" ]]; then
                        color="${GREEN}"
                    fi
                    echo -e "${color}💭 ${label}:${NC} $text"
                fi
                ;;

            "turn.completed")
                tokens_input=$(echo "$line" | jq -r '.usage.input_tokens // 0')
                tokens_output=$(echo "$line" | jq -r '.usage.output_tokens // .usage.completion_tokens // 0')
                tokens_reasoning=$(echo "$line" | jq -r '.usage.reasoning_tokens // 0')
                cost=$(echo "$line" | jq -r '.usage.total_cost // .usage.cost // 0')
                echo ""
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                echo -e "${GREEN}✅ Execução concluída (Codex)${NC}"
                echo -e "${CYAN}   Tokens: ${NC}in=$tokens_input out=$tokens_output reasoning=$tokens_reasoning"
                echo -e "${CYAN}   Custo: ${NC}\$$cost"
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                ;;

            "turn.failed")
                error_message=$(echo "$line" | jq -r '.error.message // .message // empty')
                echo ""
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                echo -e "${RED}❌ Erro na execução (Codex)${NC}"
                if [[ -n "$error_message" && "$error_message" != "null" ]]; then
                    echo -e "${RED}$error_message${NC}"
                fi
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                ;;

            "error")
                error_message=$(echo "$line" | jq -r '.message // .error.message // empty')
                echo -e "${RED}❌ Erro:${NC} $error_message"
                ;;

            "system")
                subtype=$(echo "$line" | jq -r '.subtype // empty')
                if [[ "$subtype" == "init" ]]; then
                    model=$(echo "$line" | jq -r '.model // "unknown"')
                    provider=$(echo "$line" | jq -r '.provider // empty')
                    init_label="Claude"
                    if [[ "$provider" == "gemini" ]]; then
                        init_label="Gemini"
                    fi
                    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                    echo -e "${CYAN}🤖 ${init_label} inicializado${NC}"
                    echo -e "${CYAN}   Modelo: ${YELLOW}$model${NC}"
                    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
                fi
                ;;

            "assistant")
                # Mensagem do assistente - parsing direto sem extração intermediária
                content_type=$(echo "$line" | jq -r '.message.content[0].type // empty')
                provider=$(echo "$line" | jq -r '.provider // empty')
                assistant_label="Claude"
                if [[ "$provider" == "gemini" ]]; then
                    assistant_label="Gemini"
                fi

                if [[ -n "$content_type" && "$content_type" != "null" ]]; then
                    if [[ "$content_type" == "text" ]]; then
                        text=$(echo "$line" | jq -r '.message.content[0].text // empty')
                        if [[ -n "$text" && "$text" != "null" ]]; then
                            echo -e "${GREEN}💭 ${assistant_label}:${NC} $text"
                        fi
                    elif [[ "$content_type" == "tool_use" ]]; then
                        tool_name=$(echo "$line" | jq -r '.message.content[0].name // empty')

                        echo -e "\n${YELLOW}🔧 Ferramenta: ${MAGENTA}$tool_name${NC}"

                        # Mostrar inputs da ferramenta de forma legível - parsing direto
                        case "$tool_name" in
                            "Read")
                                file_path=$(echo "$line" | jq -r '.message.content[0].input.file_path // empty')
                                echo -e "${CYAN}   📖 Lendo: ${NC}$file_path"
                                ;;
                            "Edit")
                                file_path=$(echo "$line" | jq -r '.message.content[0].input.file_path // empty')
                                echo -e "${CYAN}   ✏️  Editando: ${NC}$file_path"
                                ;;
                            "Write")
                                file_path=$(echo "$line" | jq -r '.message.content[0].input.file_path // empty')
                                echo -e "${CYAN}   📝 Escrevendo: ${NC}$file_path"
                                ;;
                            "Bash")
                                command=$(echo "$line" | jq -r '.message.content[0].input.command // empty')
                                description=$(echo "$line" | jq -r '.message.content[0].input.description // empty')
                                echo -e "${CYAN}   💻 Comando: ${NC}$command"
                                if [[ -n "$description" && "$description" != "null" ]]; then
                                    echo -e "${CYAN}   📋 Descrição: ${NC}$description"
                                fi
                                ;;
                            "Grep")
                                pattern=$(echo "$line" | jq -r '.message.content[0].input.pattern // empty')
                                path=$(echo "$line" | jq -r '.message.content[0].input.path // "."')
                                echo -e "${CYAN}   🔍 Padrão: ${NC}$pattern"
                                echo -e "${CYAN}   📂 Caminho: ${NC}$path"
                                ;;
                            "Glob")
                                pattern=$(echo "$line" | jq -r '.message.content[0].input.pattern // empty')
                                echo -e "${CYAN}   🔍 Padrão: ${NC}$pattern"
                                ;;
                            *)
                                echo -e "${CYAN}   Input:${NC}"
                                echo "$line" | jq '.message.content[0].input' 2>/dev/null || echo "(indisponível)"
                                ;;
                        esac
                    fi
                fi
                ;;

            "step_start")
                session_id=$(echo "$line" | jq -r '.sessionID // empty')
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                echo -e "${CYAN}🤖 OpenCode iniciado${NC}"
                if [[ -n "$session_id" && "$session_id" != "null" ]]; then
                    echo -e "${CYAN}   Sessão: ${YELLOW}$session_id${NC}"
                fi
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
                ;;

            "text")
                text=$(echo "$line" | jq -r '.part.text // empty')
                if [[ -n "$text" && "$text" != "null" ]]; then
                    echo -e "${GREEN}💭 OpenCode:${NC} $text"
                fi
                ;;

            "tool_use")
                tool_name=$(echo "$line" | jq -r '.part.tool // empty')
                tool_status=$(echo "$line" | jq -r '.part.state.status // empty')
                tool_file_path=$(echo "$line" | jq -r '.part.state.input.filePath // empty')
                echo -e "\n${YELLOW}🔧 Ferramenta: ${MAGENTA}$tool_name${NC}"
                if [[ -n "$tool_file_path" && "$tool_file_path" != "null" ]]; then
                    echo -e "${CYAN}   📄 Arquivo:${NC} $tool_file_path"
                fi
                if [[ -n "$tool_status" && "$tool_status" != "null" ]]; then
                    echo -e "${CYAN}   ✅ Status:${NC} $tool_status"
                fi
                ;;

            "tool_call")
                tool_name=$(echo "$line" | jq -r '.part.name // .part.tool // empty')
                tool_input=$(echo "$line" | jq -c '.part.input // empty')
                echo -e "\n${YELLOW}🔧 Ferramenta: ${MAGENTA}$tool_name${NC}"
                if [[ -n "$tool_input" && "$tool_input" != "null" ]]; then
                    echo -e "${CYAN}   Input:${NC} $tool_input"
                fi
                ;;

            "tool_result")
                tool_name=$(echo "$line" | jq -r '.part.name // .part.tool // empty')
                tool_output=$(echo "$line" | jq -r '.part.output // .part.content // empty')
                if [[ -n "$tool_output" && "$tool_output" != "null" ]]; then
                    output_preview=$(echo "$tool_output" | head -c 150 | tr '\n' ' ')
                    echo -e "${GREEN}   ✓ Resultado ${MAGENTA}$tool_name${NC}: ${output_preview}..."
                fi
                ;;

            "step_finish")
                reason=$(echo "$line" | jq -r '.part.reason // empty')
                cost=$(echo "$line" | jq -r '.part.cost // 0')
                tokens_input=$(echo "$line" | jq -r '.part.tokens.input // 0')
                tokens_output=$(echo "$line" | jq -r '.part.tokens.output // 0')
                tokens_reasoning=$(echo "$line" | jq -r '.part.tokens.reasoning // 0')

                echo ""
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                echo -e "${GREEN}✅ Execução concluída (OpenCode)${NC}"
                if [[ -n "$reason" && "$reason" != "null" ]]; then
                    echo -e "${CYAN}   Motivo: ${NC}$reason"
                fi
                echo -e "${CYAN}   Tokens: ${NC}in=$tokens_input out=$tokens_output reasoning=$tokens_reasoning"
                echo -e "${CYAN}   Custo: ${NC}\$$cost"
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                ;;

            "user")
                # Resultado de ferramenta - parsing direto
                result_type=$(echo "$line" | jq -r '.tool_use_result.type // empty')

                if [[ -n "$result_type" && "$result_type" != "null" ]]; then
                    if [[ "$result_type" == "text" ]]; then
                        # Mostrar preview do resultado (primeiras linhas)
                        file_path=$(echo "$line" | jq -r '.tool_use_result.file.filePath // empty')
                        if [[ -n "$file_path" && "$file_path" != "null" ]]; then
                            num_lines=$(echo "$line" | jq -r '.tool_use_result.file.numLines // 0')
                            echo -e "${GREEN}   ✓ Arquivo lido: ${NC}$file_path ${YELLOW}($num_lines linhas)${NC}"
                        else
                            # Outro tipo de resultado
                            content=$(echo "$line" | jq -r '.message.content[0].content // empty')
                            content_preview=$(echo "$content" | head -c 100)
                            echo -e "${GREEN}   ✓ Resultado: ${NC}${content_preview}..."
                        fi
                    fi
                else
                    # Mostrar preview do conteúdo
                    content=$(echo "$line" | jq -r '.message.content[0].content // empty')
                    if [[ -n "$content" && "$content" != "null" ]]; then
                        content_preview=$(echo "$content" | head -c 150 | tr '\n' ' ')
                        echo -e "${GREEN}   ✓ ${NC}${content_preview}..."
                    fi
                fi
                ;;

            "result")
                subtype=$(echo "$line" | jq -r '.subtype // empty')
                result_text=$(echo "$line" | jq -r '.result // empty')
                is_error=$(echo "$line" | jq -r '.is_error // false')

                echo ""
                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

                if [[ "$is_error" == "true" ]]; then
                    echo -e "${RED}❌ Erro na execução${NC}"
                    echo -e "${RED}$result_text${NC}"
                elif [[ "$subtype" == "success" ]]; then
                    echo -e "${GREEN}✅ Execução concluída com sucesso${NC}"

                    # Mostrar estatísticas
                    duration=$(echo "$line" | jq -r '.duration_ms // 0')
                    num_turns=$(echo "$line" | jq -r '.num_turns // 0')
                    cost=$(echo "$line" | jq -r '.total_cost_usd // 0')

                    echo -e "${CYAN}   ⏱  Duração: ${NC}${duration}ms"
                    echo -e "${CYAN}   🔄 Turnos: ${NC}$num_turns"
                    echo -e "${CYAN}   💰 Custo: ${NC}\$$cost"

                    # Mostrar resultado final
                    if [[ -n "$result_text" && "$result_text" != "null" ]]; then
                        echo -e "\n${GREEN}📄 Resultado Final:${NC}"
                        echo "$result_text"
                    fi
                fi

                echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
                ;;
        esac
    done
}

# Se executado diretamente, processar stdin
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    render_claude_stream
fi
