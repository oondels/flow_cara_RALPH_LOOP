#!/bin/bash

emit_claude_init() {
    local model=$1
    jq -c -n --arg model "$model" '{"type":"system","subtype":"init","model":$model,"provider":"codex"}'
}

emit_claude_text() {
    local text=$1
    jq -c -n --arg text "$text" '{"type":"assistant","provider":"codex","message":{"content":[{"type":"text","text":$text}]}}'
}

emit_claude_tool_use() {
    local name=$1
    local input=$2
    jq -c -n --arg name "$name" --argjson input "$input" '{"type":"assistant","provider":"codex","message":{"content":[{"type":"tool_use","name":$name,"input":$input}]}}'
}

emit_claude_tool_result() {
    local output=$1
    jq -c -n --arg output "$output" '{"type":"user","tool_use_result":{"type":"text"},"message":{"content":[{"content":$output}]}}'
}

emit_claude_result() {
    local result=$1
    jq -c -n --arg result "$result" '{"type":"result","subtype":"success","is_error":false,"result":$result,"provider":"codex"}'
}

emit_claude_error() {
    local message=$1
    jq -c -n --arg message "$message" '{"type":"result","subtype":"error","is_error":true,"result":$message,"provider":"codex"}'
}

render_codex_stream() {
    while IFS= read -r line; do
        if ! echo "$line" | jq empty 2>/dev/null; then
            echo "$line"
            continue
        fi

        event_type=$(echo "$line" | jq -r '.type // empty')
        if [[ -z "$event_type" || "$event_type" == "null" ]]; then
            echo "$line"
            continue
        fi

        if [[ "$event_type" == "thread.started" ]]; then
            model=$(echo "$line" | jq -r '.model // .thread.model // "unknown"')
            emit_claude_init "$model"
            continue
        fi

        if [[ "$event_type" == "message.delta" || "$event_type" == "message.completed" || "$event_type" == "response.output_text.delta" || "$event_type" == "response.output_text.done" ]]; then
            text=$(echo "$line" | jq -r '.delta.text // .message.content[0].text // .text // empty')
            if [[ -n "$text" && "$text" != "null" ]]; then
                emit_claude_text "$text"
            fi
            continue
        fi

        if [[ "$event_type" == "item.started" || "$event_type" == "item.completed" ]]; then
            item_type=$(echo "$line" | jq -r '.item.type // empty')
            if [[ "$item_type" == "command_execution" ]]; then
                command=$(echo "$line" | jq -r '.item.command // empty')
                if [[ -n "$command" && "$command" != "null" ]]; then
                    emit_claude_tool_use "Bash" "$(jq -n --arg command "$command" '{command:$command}')"
                fi
                output=$(echo "$line" | jq -r '.item.aggregated_output // empty')
                if [[ -n "$output" && "$output" != "null" ]]; then
                    emit_claude_tool_result "$output"
                fi
                continue
            fi
            if [[ "$item_type" == "file_change" ]]; then
                path=$(echo "$line" | jq -r '.item.path // empty')
                action=$(echo "$line" | jq -r '.item.action // empty')
                if [[ -n "$path" && "$path" != "null" ]]; then
                    emit_claude_tool_use "Edit" "$(jq -n --arg file_path "$path" --arg action "$action" '{file_path:$file_path,action:$action}')"
                fi
                continue
            fi
            if [[ "$item_type" == "reasoning" || "$item_type" == "message" || "$item_type" == "agent_message" || "$item_type" == "assistant_message" ]]; then
                text=$(echo "$line" | jq -r '.item.text // .item.message // empty')
                if [[ -n "$text" && "$text" != "null" ]]; then
                    emit_claude_text "$text"
                fi
                continue
            fi
        fi

        if [[ "$event_type" == "turn.completed" ]]; then
            summary=$(echo "$line" | jq -r '.summary // empty')
            if [[ -n "$summary" && "$summary" != "null" ]]; then
                emit_claude_result "$summary"
            else
                emit_claude_result ""
            fi
            continue
        fi

        if [[ "$event_type" == "turn.failed" || "$event_type" == "error" ]]; then
            error_message=$(echo "$line" | jq -r '.error.message // .message // empty')
            emit_claude_error "$error_message"
            continue
        fi

        echo "$line"
    done
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    render_codex_stream
fi
