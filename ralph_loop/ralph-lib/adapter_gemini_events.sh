#!/bin/bash

render_gemini_stream() {
    while IFS= read -r line; do
        if ! echo "$line" | jq empty 2>/dev/null; then
            continue
        fi

        event_type=$(echo "$line" | jq -r '.type // empty')
        timestamp=$(echo "$line" | jq -r '.timestamp // empty')

        if [[ -z "$event_type" || "$event_type" == "null" ]]; then
            echo "$line"
            continue
        fi

        if [[ "$event_type" == "init" ]]; then
            model=$(echo "$line" | jq -r '.model // .model_id // "unknown"')
            jq -c -n --arg model "$model" --arg timestamp "$timestamp" '{"type":"system","subtype":"init","model":$model,"provider":"gemini"} | if $timestamp != "" then .timestamp=$timestamp else . end'
            continue
        fi

        if [[ "$event_type" == "message" ]]; then
            role=$(echo "$line" | jq -r '.role // .message.role // "assistant"')
            text=$(echo "$line" | jq -r '.message.content // .content // .text // .delta // empty')
            if [[ -z "$text" || "$text" == "null" ]]; then
                continue
            fi
            if echo "$text" | grep -q "--- SYSTEM PROMPT ---"; then
                continue
            fi
            if [[ "$role" != "assistant" ]]; then
                continue
            fi
            jq -c -n --arg text "$text" --arg timestamp "$timestamp" '{"type":"assistant","provider":"gemini","message":{"content":[{"type":"text","text":$text}]}} | if $timestamp != "" then .timestamp=$timestamp else . end'
            continue
        fi

        if [[ "$event_type" == "tool_use" ]]; then
            tool_name=$(echo "$line" | jq -r '.tool_name // .name // .tool // empty')
            tool_input=$(echo "$line" | jq -c '.parameters // .input // .arguments // .args // {}')
            if [[ -z "$tool_input" || "$tool_input" == "null" ]]; then
                tool_input="{}"
            fi
            case "$tool_name" in
                read_file) tool_name="Read" ;;
                write_file) tool_name="Write" ;;
                edit_file) tool_name="Edit" ;;
                replace) tool_name="Edit" ;;
                run_shell_command|bash|shell) tool_name="Bash" ;;
            esac
            jq -c -n --arg name "$tool_name" --argjson input "$tool_input" --arg timestamp "$timestamp" '{"type":"assistant","provider":"gemini","message":{"content":[{"type":"tool_use","name":$name,"input":$input}]}} | if $timestamp != "" then .timestamp=$timestamp else . end'
            continue
        fi

        if [[ "$event_type" == "tool_result" ]]; then
            output=$(echo "$line" | jq -r '.output // .result // .content // .message // empty')
            status=$(echo "$line" | jq -r '.status // empty')
            tool_id=$(echo "$line" | jq -r '.tool_id // empty')
            if [[ -z "$output" || "$output" == "null" ]]; then
                if [[ -n "$status" || -n "$tool_id" ]]; then
                    output="status=${status:-unknown} tool_id=${tool_id:-unknown}"
                fi
            fi
            jq -c -n --arg output "$output" --arg timestamp "$timestamp" '{"type":"user","tool_use_result":{"type":"text"},"message":{"content":[{"content":$output}]}} | if $timestamp != "" then .timestamp=$timestamp else . end'
            continue
        fi

        if [[ "$event_type" == "error" ]]; then
            error_message=$(echo "$line" | jq -r '.message // .error.message // empty')
            jq -c -n --arg message "$error_message" --arg timestamp "$timestamp" '{"type":"error","message":$message,"provider":"gemini"} | if $timestamp != "" then .timestamp=$timestamp else . end'
            continue
        fi

        if [[ "$event_type" == "result" ]]; then
            status=$(echo "$line" | jq -r '.status // empty')
            result_text=$(echo "$line" | jq -r '.result // .message // .final // empty')
            is_error="false"
            if [[ "$status" == "error" || "$status" == "failed" ]]; then
                is_error="true"
            fi
            if [[ "$is_error" == "true" ]]; then
                jq -c -n --arg result "$result_text" --arg timestamp "$timestamp" '{"type":"result","subtype":"error","is_error":true,"result":$result,"provider":"gemini"} | if $timestamp != "" then .timestamp=$timestamp else . end'
                continue
            fi
            jq -c -n --arg result "$result_text" --arg timestamp "$timestamp" '{"type":"result","subtype":"success","is_error":false,"result":$result,"provider":"gemini"} | if $timestamp != "" then .timestamp=$timestamp else . end'
            continue
        fi

        echo "$line"
    done
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    render_gemini_stream
fi
