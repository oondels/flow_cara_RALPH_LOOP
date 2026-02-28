#!/bin/bash

emit_claude_init() {
    local model=$1
    jq -c -n --arg model "$model" '{"type":"system","subtype":"init","model":$model,"provider":"opencode"}'
}

emit_claude_text() {
    local text=$1
    jq -c -n --arg text "$text" '{"type":"assistant","provider":"opencode","message":{"content":[{"type":"text","text":$text}]}}'
}

emit_claude_tool_use() {
    local name=$1
    local input=$2
    jq -c -n --arg name "$name" --argjson input "$input" '{"type":"assistant","provider":"opencode","message":{"content":[{"type":"tool_use","name":$name,"input":$input}]}}'
}

emit_claude_tool_result() {
    local output=$1
    jq -c -n --arg output "$output" '{"type":"user","tool_use_result":{"type":"text"},"message":{"content":[{"content":$output}]}}'
}

emit_claude_result() {
    local result=$1
    jq -c -n --arg result "$result" '{"type":"result","subtype":"success","is_error":false,"result":$result,"provider":"opencode"}'
}

render_opencode_stream() {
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

        if [[ "$event_type" == "step_start" ]]; then
            model=$(echo "$line" | jq -r '.model // "unknown"')
            emit_claude_init "$model"
            continue
        fi

        if [[ "$event_type" == "text" ]]; then
            text=$(echo "$line" | jq -r '.part.text // empty')
            if [[ -n "$text" && "$text" != "null" ]]; then
                emit_claude_text "$text"
            fi
            continue
        fi

        if [[ "$event_type" == "tool_use" || "$event_type" == "tool_call" ]]; then
            tool_name=$(echo "$line" | jq -r '.part.tool // .part.name // empty')
            tool_input=$(echo "$line" | jq -c '.part.input // {}')
            emit_claude_tool_use "$tool_name" "$tool_input"
            continue
        fi

        if [[ "$event_type" == "tool_result" ]]; then
            tool_output=$(echo "$line" | jq -r '.part.output // .part.content // empty')
            if [[ -n "$tool_output" && "$tool_output" != "null" ]]; then
                emit_claude_tool_result "$tool_output"
            fi
            continue
        fi

        if [[ "$event_type" == "step_finish" ]]; then
            reason=$(echo "$line" | jq -r '.part.reason // empty')
            emit_claude_result "$reason"
            continue
        fi

        echo "$line"
    done
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    render_opencode_stream
fi
