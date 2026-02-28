#!/bin/bash
# ralph.sh - Unified Ralph Entrypoint with Smart Loop Detection
# Detects existing loops and offers intelligent options

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RALPH_DIR="$SCRIPT_DIR/.ralph"
LOCK_DIR="$RALPH_DIR/locks"
RUNS_DIR="$RALPH_DIR/registry/runs"

# ============================================================================
# Auto-fix CRLF line endings (Windows compatibility)
# ============================================================================
fix_crlf() {
    local file="$1"
    if grep -q $'\r' "$file" 2>/dev/null; then
        sed -i 's/\r$//' "$file" 2>/dev/null || true
    fi
}

# Fix all shell scripts on first run (only if needed)
if grep -q $'\r' "$SCRIPT_DIR/ralph_core.sh" 2>/dev/null; then
    echo "Fixing line endings..."
    fix_crlf "$SCRIPT_DIR/ralph.sh"
    fix_crlf "$SCRIPT_DIR/ralph_core.sh"
    for f in "$SCRIPT_DIR"/ralph-lib/*.sh; do
        fix_crlf "$f"
    done
    # Re-exec self after fix
    exec "$0" "$@"
fi

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Ensure directories exist
mkdir -p "$LOCK_DIR" "$RALPH_DIR/registry/runs" "$RALPH_DIR/registry/claims" "$RALPH_DIR/registry/archive"

# ============================================================================
# Loop Detection Functions
# ============================================================================

# Get list of active Ralph loops (PIDs that are still running)
get_active_loops() {
    local active_loops=()
    
    # Check if directory has any json files
    if [[ ! -d "$RUNS_DIR" ]]; then
        return 0
    fi
    
    shopt -s nullglob
    local files=("$RUNS_DIR"/*.json)
    shopt -u nullglob
    
    for run_file in "${files[@]}"; do
        [[ -e "$run_file" ]] || continue
        
        if command -v jq &>/dev/null; then
            local pid=$(jq -r '.pid // empty' "$run_file")
            local status=$(jq -r '.status // empty' "$run_file")
            local run_id=$(jq -r '.run_id // empty' "$run_file")
            
            # Check if process is still running
            if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
                if [[ "$status" == "in_progress" || "$status" == "started" ]]; then
                    active_loops+=("$run_id|$pid|$run_file")
                fi
            fi
        fi
    done
    
    printf '%s\n' "${active_loops[@]}"
}

# Get count of active loops
count_active_loops() {
    local count=0
    local loops=$(get_active_loops)
    
    if [[ -n "$loops" ]]; then
        count=$(echo "$loops" | wc -l)
    fi
    
    echo "$count"
}

# Check if this is the first loop (no active loops)
is_first_loop() {
    local count=$(count_active_loops)
    [[ "$count" -eq 0 ]]
}

# Kill a specific loop by run_id
kill_loop() {
    local run_id="$1"
    local run_file="$RUNS_DIR/${run_id}.json"
    
    if [[ -f "$run_file" ]] && command -v jq &>/dev/null; then
        local pid=$(jq -r '.pid // empty' "$run_file")
        
        if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
            echo -e "${YELLOW}Killing loop $run_id (PID: $pid)...${NC}"
            kill "$pid" 2>/dev/null || true
            sleep 1
            kill -9 "$pid" 2>/dev/null || true
        fi
        
        # Update status
        source "$SCRIPT_DIR/ralph-lib/registry.sh"
        update_run_status "$run_id" "killed"
        deregister_run "$run_id"
    fi
}

# ============================================================================
# Help
# ============================================================================

show_help() {
    echo -e "${BLUE}Ralph Loop - Intelligent Entrypoint${NC}"
    echo ""
    echo "Usage:"
    echo "  ./ralph.sh                   Start Ralph (detects existing loops)"
    echo "  ./ralph.sh --dashboard       Show active loops dashboard"
    echo "  ./ralph.sh --merge-ready     Merge completed runs"
    echo "  ./ralph.sh --cleanup         Clean up finished loops"
    echo "  ./ralph.sh --help            Show this help"
    echo ""
}

# ============================================================================
# Dashboard
# ============================================================================

show_dashboard() {
    source "$SCRIPT_DIR/ralph-lib/registry.sh"
    
    if [[ -t 1 ]]; then
        clear
    fi
    echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║                        RALPH LOOPS DASHBOARD                          ║${NC}"
    echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    local active_count=0
    
    printf "${CYAN}%-12s │ %-10s │ %-25s │ %-10s │ %-8s${NC}\n" "RUN ID" "PID" "CURRENT TASK" "PROGRESS" "STATUS"
    echo "─────────────┼────────────┼───────────────────────────┼────────────┼──────────"
    
    if [[ -d "$RUNS_DIR" ]]; then
        shopt -s nullglob
        local files=("$RUNS_DIR"/*.json)
        shopt -u nullglob
        
        for run_file in "${files[@]}"; do
            [[ -e "$run_file" ]] || continue
            
            if command -v jq &>/dev/null; then
                local run_id=$(jq -r '.run_id // "unknown"' "$run_file")
                local pid=$(jq -r '.pid // "-"' "$run_file")
                local status=$(jq -r '.status // "unknown"' "$run_file")
                local current_task=$(jq -r '.current_task // "-"' "$run_file")
                local progress=$(jq -r '.progress // "-"' "$run_file")
                
                # Check if still running
                local is_running="no"
                if [[ "$pid" != "-" ]] && kill -0 "$pid" 2>/dev/null; then
                    is_running="yes"
                    active_count=$((active_count + 1))
                else
                    status="stopped"
                fi
                
                # Truncate long values
                run_id="${run_id:0:11}"
                current_task="${current_task:0:24}"
                
                # Color based on status
                local status_color="$NC"
                case "$status" in
                    "in_progress") status_color="$GREEN" ;;
                    "stopped"|"killed") status_color="$RED" ;;
                    "ready_for_merge") status_color="$YELLOW" ;;
                esac
                
                printf "%-12s │ %-10s │ %-25s │ %-10s │ ${status_color}%-8s${NC}\n" \
                    "$run_id" "$pid" "$current_task" "$progress" "$status"
            fi
        done
    fi
    
    echo ""
    echo -e "${CYAN}Active loops: $active_count${NC}"
    echo ""
    echo "Commands:"
    echo "  ./ralph.sh              - Start/add loop"
    echo "  ./ralph.sh --merge-ready - Merge completed runs"
    echo "  ./ralph.sh --cleanup    - Clean up finished loops"
    echo ""
}

# ============================================================================
# Main Menu with Smart Detection
# ============================================================================

show_smart_menu() {
    # Load registry to ensure paths are correct
    source "$SCRIPT_DIR/ralph-lib/registry.sh"
    
    local active_loops=$(get_active_loops)
    local loop_count=$(count_active_loops)
    
    clear
    echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║          🤖 RALPH - AUTONOMOUS AGENT               ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if [[ $loop_count -eq 0 ]]; then
        # No active loops - simple start
        echo -e "${GREEN}No active loops detected.${NC}"
        echo ""
        echo "1) 🚀 Start Ralph Loop"
        echo "2) 📊 Dashboard"
        echo "3) 🚪 Exit"
        echo ""
        
        read -p "Select option: " choice
        
        case "$choice" in
            1)
                start_first_loop
                ;;
            2)
                show_dashboard
                read -p "Press Enter to continue..."
                show_smart_menu
                ;;
            3)
                echo -e "${YELLOW}Exiting...${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid option${NC}"
                sleep 1
                show_smart_menu
                ;;
        esac
    else
        # Active loops detected - offer options
        echo -e "${YELLOW}⚠️  Active loop(s) detected: $loop_count${NC}"
        echo ""
        
        # Show active loops briefly
        echo -e "${CYAN}Active loops:${NC}"
        while IFS='|' read -r run_id pid run_file; do
            [[ -z "$run_id" ]] && continue
            echo "  • $run_id (PID: $pid)"
        done <<< "$active_loops"
        echo ""
        
        echo "1) 🔄 Open another loop (parallel)"
        echo "2) ⚡ Kill all and start fresh"
        echo "3) Start Co-Ralph Loop"
        echo "4) 📊 Dashboard"
        echo "5) 🚪 Exit"
        echo ""
        
        read -p "Select option: " choice
        
        case "$choice" in
            1)
                start_parallel_loop
                ;;
            2)
                kill_all_and_restart
                ;;
            3)
                start_co_ralph_loop
                ;;
            4)
                show_dashboard
                read -p "Press Enter to continue..."
                show_smart_menu
                ;;
            5)
                echo -e "${YELLOW}Exiting...${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid option${NC}"
                sleep 1
                show_smart_menu
                ;;
        esac
    fi
}

start_co_ralph_loop() {
    echo -e "${CYAN}Starting Co-Ralph Loop...${NC}"
    echo ""
    
    source "$SCRIPT_DIR/ralph-lib/registry.sh"
    source "$SCRIPT_DIR/ralph-lib/orchestrator.sh"
    
    init_registry
    
    local loop_count=$(count_active_loops)
    local worker_index=$((loop_count + 1))
    
    # Create worktree for Co-Ralph
    local worktree_path=$(create_worker_worktree "co-ralph-$worker_index" 2>&1 | tail -1)
    
    if [[ -z "$worktree_path" ]] || [[ ! -d "$worktree_path" ]]; then
        echo -e "${RED}Failed to create worktree for Co-Ralph${NC}"
        read -p "Press Enter to continue..."
        show_smart_menu
        return
    fi
    
    echo -e "${GREEN}Worktree created for Co-Ralph: $worktree_path${NC}"
    
    # Generate run ID and register
    local run_id=$(generate_run_id)
    local branch_name=$(cd "$worktree_path" && git branch --show-current)
    
    register_run "$run_id" "$worktree_path" "$branch_name" "pending" "pending"
    
    # Set environment for Co-Ralph mode
    export RALPH_WORKER_MODE="true"
    export RALPH_WORKER_RUN_ID="$run_id"
    export RALPH_RUN_ID="$run_id"
    export RALPH_CO_RALPH_MODE="true" # Specific flag for Co-Ralph
    
    echo -e "${GREEN}Starting Co-Ralph loop in worktree...${NC}"
    echo -e "${YELLOW}Run ID: $run_id${NC}"
    echo ""
    
    # Change to worktree and execute
    cd "$worktree_path"
    exec bash "$SCRIPT_DIR/ralph_core.sh"
}

# ============================================================================
# Start Functions
# ============================================================================

# Start the first loop (no worktree needed)
start_first_loop() {
    echo -e "${GREEN}Starting Ralph loop (standard mode)...${NC}"
    echo ""
    
    # Register this run
    source "$SCRIPT_DIR/ralph-lib/registry.sh"
    init_registry
    
    local run_id=$(generate_run_id)
    local current_branch=$(git branch --show-current)
    
    # Register with PID placeholder (will be updated)
    register_run "$run_id" "$SCRIPT_DIR" "$current_branch" "pending" "pending"
    
    # Update with actual PID when ralph_core starts
    export RALPH_RUN_ID="$run_id"
    export RALPH_FIRST_LOOP="true"
    
    # Start the core loop
    exec bash "$SCRIPT_DIR/ralph_core.sh"
}

# Start a parallel loop (needs worktree)
start_parallel_loop() {
    echo -e "${CYAN}Starting parallel loop (worktree mode)...${NC}"
    echo ""
    
    source "$SCRIPT_DIR/ralph-lib/registry.sh"
    source "$SCRIPT_DIR/ralph-lib/orchestrator.sh"
    
    init_registry
    
    local loop_count=$(count_active_loops)
    local worker_index=$((loop_count + 1))
    
    # Create worktree
    local worktree_path=$(create_worker_worktree "$worker_index" 2>&1 | tail -1)
    
    if [[ -z "$worktree_path" ]] || [[ ! -d "$worktree_path" ]]; then
        echo -e "${RED}Failed to create worktree${NC}"
        read -p "Press Enter to continue..."
        show_smart_menu
        return
    fi
    
    echo -e "${GREEN}Worktree created: $worktree_path${NC}"
    
    # Generate run ID and register
    local run_id=$(generate_run_id)
    local branch_name=$(cd "$worktree_path" && git branch --show-current)
    
    register_run "$run_id" "$worktree_path" "$branch_name" "pending" "pending"
    
    # Set environment for parallel mode
    export RALPH_WORKER_MODE="true"
    export RALPH_WORKER_RUN_ID="$run_id"
    export RALPH_RUN_ID="$run_id"
    
    echo -e "${GREEN}Starting loop in worktree...${NC}"
    echo -e "${YELLOW}Run ID: $run_id${NC}"
    echo ""
    
    # Change to worktree and execute
    cd "$worktree_path"
    exec bash "$SCRIPT_DIR/ralph_core.sh"
}

# Kill all loops and start fresh
kill_all_and_restart() {
    echo -e "${YELLOW}Killing all active loops...${NC}"
    
    source "$SCRIPT_DIR/ralph-lib/registry.sh"
    
    local active_loops=$(get_active_loops)
    
    while IFS='|' read -r run_id pid run_file; do
        [[ -z "$run_id" ]] && continue
        kill_loop "$run_id"
    done <<< "$active_loops"
    
    echo -e "${GREEN}All loops killed.${NC}"
    sleep 1
    
    # Start fresh
    start_first_loop
}

# ============================================================================
# Cleanup
# ============================================================================

cleanup_finished() {
    source "$SCRIPT_DIR/ralph-lib/registry.sh"
    source "$SCRIPT_DIR/ralph-lib/orchestrator.sh"
    
    init_registry
    
    echo -e "${CYAN}Cleaning up finished loops...${NC}"
    
    if [[ -d "$RUNS_DIR" ]]; then
        shopt -s nullglob
        local files=("$RUNS_DIR"/*.json)
        shopt -u nullglob
        
        for run_file in "${files[@]}"; do
            [[ -e "$run_file" ]] || continue
            
            if command -v jq &>/dev/null; then
                local run_id=$(jq -r '.run_id' "$run_file")
                local pid=$(jq -r '.pid // empty' "$run_file")
                local status=$(jq -r '.status' "$run_file")
                local worktree_path=$(jq -r '.worktree_path // empty' "$run_file")
                
                # Check if process is still running
                local is_running="no"
                if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
                    is_running="yes"
                fi
                
                # Safety check: Heartbeat (if recent activity detected, do not clean)
                local last_heartbeat=$(jq -r '.last_heartbeat_utc // empty' "$run_file")
                local is_recent="no"
                if [[ -n "$last_heartbeat" ]]; then
                    local last_ts=$(date -d "$last_heartbeat" +%s 2>/dev/null || echo "0")
                    local now_ts=$(date +%s)
                    local diff=$((now_ts - last_ts))
                    
                    # If activity in last 60 seconds, consider active even if PID check failed
                    if [[ $diff -lt 60 ]]; then
                        is_recent="yes"
                    fi
                fi
                
                # Clean up ONLY if not running AND not recently active
                if [[ "$is_running" == "no" ]]; then
                    if [[ "$is_recent" == "yes" ]]; then
                        echo "⚠️  Skipping cleanup for $run_id: Process not found but heartbeat is recent (<60s)."
                    else
                        echo "Cleaning: $run_id"
                        
                        # Cleanup worktree if exists and is not the main repo
                        if [[ -n "$worktree_path" ]] && [[ "$worktree_path" != "$SCRIPT_DIR" ]] && [[ -d "$worktree_path" ]]; then
                        echo "  Removing worktree: $worktree_path"
                        cleanup_worktree "$worktree_path" "true"
                        
                        # Double check if removed
                        if [[ -d "$worktree_path" ]]; then
                            echo "  ⚠️ Worktree directory still exists, trying aggressive remove..."
                            rm -rf "$worktree_path" 2>/dev/null
                        fi
                        
                        # Prune to ensure git knows it's gone
                        git worktree prune 2>/dev/null
                    fi
                    
                    deregister_run "$run_id"
                    fi
                fi
            fi
        done
    fi
    
    # Final aggressive prune of abandoned worktrees
    echo "Pruning abandoned worktrees..."
    git worktree prune 2>/dev/null || true
    
    # Remove empty worktree dirs if any
    if [[ -d ".worktrees" ]]; then
        find ".worktrees" -maxdepth 1 -type d -empty -delete 2>/dev/null || true
    fi
    
    echo -e "${GREEN}Cleanup complete.${NC}"
}

# ============================================================================
# Argument Parsing
# ============================================================================

case "${1:-}" in
    --dashboard|--list)
        show_dashboard
        exit 0
        ;;
    --merge-ready)
        source "$SCRIPT_DIR/ralph-lib/registry.sh"
        source "$SCRIPT_DIR/ralph-lib/orchestrator.sh"
        merge_ready_runs
        exit 0
        ;;
    --cleanup)
        cleanup_finished
        exit 0
        ;;
    --help|-h)
        show_help
        exit 0
        ;;
    "")
        # No args - show smart menu
        show_smart_menu
        ;;
    *)
        echo -e "${RED}Unknown argument: $1${NC}"
        show_help
        exit 1
        ;;
esac
