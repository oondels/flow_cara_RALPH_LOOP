#!/bin/bash
# ralph-lib/registry.sh - Registry management for parallel Ralph instances

if grep -q $'\r' "$0" 2>/dev/null; then sed -i 's/\r$//' "$0" 2>/dev/null || true; exec "$0" "$@"; fi

# Locate repo root (walk up until .git found)
get_repo_root() {
    local dir="$PWD"
    while [[ "$dir" != "/" ]]; do
        if [[ -d "$dir/.git" ]]; then
            echo "$dir"
            return 0
        fi
        dir=$(dirname "$dir")
    done
    echo "$PWD"  # Fallback to current directory
}

REPO_ROOT=$(get_repo_root)
REGISTRY_ROOT="${RALPH_REGISTRY_PATH:-$REPO_ROOT/.ralph/registry}"
RUNS_DIR="$REGISTRY_ROOT/runs"
CLAIMS_DIR="$REGISTRY_ROOT/claims"
CONFLICTS_DIR="$REGISTRY_ROOT/conflicts"
ARCHIVE_DIR="$REGISTRY_ROOT/archive"

# Initialize registry directories
init_registry() {
    mkdir -p "$RUNS_DIR" "$CLAIMS_DIR" "$CONFLICTS_DIR" "$ARCHIVE_DIR"
}

# Generate unique run ID
generate_run_id() {
    local timestamp=$(date -u +"%Y%m%d-%H%M%S")
    local random=$(printf "%04x" $RANDOM)
    echo "ralph-${timestamp}-${random}"
}

# Register a new run
# Args: run_id, worktree_path, branch_name, engine, model
register_run() {
    local run_id="$1"
    local worktree_path="$2"
    local branch_name="$3"
    local engine="$4"
    local model="$5"
    
    init_registry
    
    local run_file="$RUNS_DIR/${run_id}.json"
    local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    cat > "$run_file" <<EOF
{
  "run_id": "$run_id",
  "started_at_utc": "$now",
  "ended_at_utc": null,
  "repo_root_path": "$REPO_ROOT",
  "worktree_path": "$worktree_path",
  "base_branch": "$(git branch --show-current 2>/dev/null || echo "unknown")",
  "merge_target_branch": "${RALPH_MERGE_TARGET:-master}",
  "branch_name": "$branch_name",
  "engine": "$engine",
  "model": "$model",
  "pid": $$,
  "log_dir": "$worktree_path/.ralph/logs",
  "metrics_dir": "$worktree_path/.ralph/metrics",
  "state_file": "$worktree_path/.ralph/.loop_state",
  "last_output_file": "$worktree_path/.ralph/last_output.txt",
  "progress_file": "",
  "last_heartbeat_utc": "$now",
  "status": "started",
  "outputs": [],
  "changes": [],
  "merge_attempts": 0,
  "last_commit_id": ""
}
EOF
}

# Update heartbeat for a run
update_heartbeat() {
    local run_id="$1"
    local run_file="$RUNS_DIR/${run_id}.json"
    
    if [[ ! -f "$run_file" ]]; then
        return 1
    fi
    
    local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    if command -v jq &>/dev/null; then
        jq --arg ts "$now" '.last_heartbeat_utc = $ts' "$run_file" > "$run_file.tmp" && mv "$run_file.tmp" "$run_file"
    fi
}

# Update run status
update_run_status() {
    local run_id="$1"
    local status="$2"
    local run_file="$RUNS_DIR/${run_id}.json"
    
    if [[ ! -f "$run_file" ]]; then
        return 1
    fi
    
    if command -v jq &>/dev/null; then
        jq --arg status "$status" '.status = $status' "$run_file" > "$run_file.tmp" && mv "$run_file.tmp" "$run_file"
    fi
}

# Update run PID
update_run_pid() {
    local run_id="$1"
    local pid="$2"
    local run_file="$RUNS_DIR/${run_id}.json"
    
    if [[ ! -f "$run_file" ]]; then
        return 1
    fi
    
    if command -v jq &>/dev/null; then
        jq --arg pid "$pid" '.pid = ($pid | tonumber)' "$run_file" > "$run_file.tmp" && mv "$run_file.tmp" "$run_file"
    fi
}

# Update current task being worked on
update_run_current_task() {
    local run_id="$1"
    local task_id="$2"
    local run_file="$RUNS_DIR/${run_id}.json"
    
    if [[ ! -f "$run_file" ]]; then
        return 1
    fi
    
    if command -v jq &>/dev/null; then
        jq --arg task "$task_id" '.current_task = $task' "$run_file" > "$run_file.tmp" && mv "$run_file.tmp" "$run_file"
    fi
}

# Update progress (e.g., "3/10" or "30%")
update_run_progress() {
    local run_id="$1"
    local progress="$2"
    local run_file="$RUNS_DIR/${run_id}.json"
    
    if [[ ! -f "$run_file" ]]; then
        return 1
    fi
    
    if command -v jq &>/dev/null; then
        jq --arg prog "$progress" '.progress = $prog' "$run_file" > "$run_file.tmp" && mv "$run_file.tmp" "$run_file"
    fi
}

# Deregister a run (move to archive)
deregister_run() {
    local run_id="$1"
    local run_file="$RUNS_DIR/${run_id}.json"
    
    if [[ -f "$run_file" ]]; then
        local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
        if command -v jq &>/dev/null; then
            jq --arg ts "$now" '.ended_at_utc = $ts' "$run_file" > "$run_file.tmp" && mv "$run_file.tmp" "$run_file"
        fi
        mv "$run_file" "$ARCHIVE_DIR/"
    fi
}

# List all active runs
list_runs() {
    init_registry
    for run_file in "$RUNS_DIR"/*.json; do
        [[ -e "$run_file" ]] || continue
        if command -v jq &>/dev/null; then
            jq -r '"\(.run_id)|\(.status)|\(.worktree_path)|\(.branch_name)|\(.engine)|\(.model)|\(.started_at_utc)|\(.pid)"' "$run_file"
        else
            echo "$(basename "$run_file" .json)|unknown|unknown|unknown|unknown|unknown|unknown|unknown"
        fi
    done
}

# Check if run is stale (heartbeat older than TTL)
is_run_stale() {
    local run_id="$1"
    local run_file="$RUNS_DIR/${run_id}.json"
    local ttl_minutes="${RALPH_STALE_TTL_MINUTES:-30}"
    
    if [[ ! -f "$run_file" ]]; then
        echo "true"
        return 0
    fi
    
    if ! command -v jq &>/dev/null; then
        echo "false"
        return 0
    fi
    
    local last_heartbeat=$(jq -r '.last_heartbeat_utc' "$run_file")
    local now_epoch=$(date +%s)
    local heartbeat_epoch=$(date -d "$last_heartbeat" +%s 2>/dev/null || echo "$now_epoch")
    local age_minutes=$(( (now_epoch - heartbeat_epoch) / 60 ))
    
    if [[ $age_minutes -gt $ttl_minutes ]]; then
        echo "true"
    else
        echo "false"
    fi
}

# Clean stale runs
clean_stale_runs() {
    init_registry
    for run_file in "$RUNS_DIR"/*.json; do
        [[ -e "$run_file" ]] || continue
        local run_id=$(basename "$run_file" .json)
        if [[ "$(is_run_stale "$run_id")" == "true" ]]; then
            update_run_status "$run_id" "stale"
            echo "Marked as stale: $run_id"
        fi
    done
}

# Claim management
acquire_claim() {
    local task_id="$1"
    local run_id="$2"
    local claim_file="$CLAIMS_DIR/${task_id}.lock.json"
    local ttl_minutes="${RALPH_CLAIM_TTL_MINUTES:-30}"
    
    init_registry
    
    # Check if claim exists and is valid
    if [[ -f "$claim_file" ]]; then
        if command -v jq &>/dev/null; then
            local claim_run_id=$(jq -r '.run_id' "$claim_file")
            local expires_at=$(jq -r '.expires_at_utc' "$claim_file")
            local now_epoch=$(date +%s)
            local expires_epoch=$(date -d "$expires_at" +%s 2>/dev/null || echo "0")
            
            if [[ $now_epoch -lt $expires_epoch ]]; then
                echo "claimed_by_$claim_run_id"
                return 1
            fi
        fi
    fi
    
    # Acquire claim
    local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    local expires=$(date -u -d "+${ttl_minutes} minutes" +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    cat > "$claim_file" <<EOF
{
  "run_id": "$run_id",
  "task_id": "$task_id",
  "acquired_at_utc": "$now",
  "expires_at_utc": "$expires",
  "heartbeat_utc": "$now"
}
EOF
    
    echo "success"
}

# Release claim
release_claim() {
    local task_id="$1"
    local claim_file="$CLAIMS_DIR/${task_id}.lock.json"
    
    if [[ -f "$claim_file" ]]; then
        rm -f "$claim_file"
    fi
}

# Update claim heartbeat
update_claim_heartbeat() {
    local task_id="$1"
    local claim_file="$CLAIMS_DIR/${task_id}.lock.json"
    
    if [[ ! -f "$claim_file" ]]; then
        return 1
    fi
    
    local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    
    if command -v jq &>/dev/null; then
        jq --arg ts "$now" '.heartbeat_utc = $ts' "$claim_file" > "$claim_file.tmp" && mv "$claim_file.tmp" "$claim_file"
    fi
}

export -f init_registry
export -f generate_run_id
export -f register_run
export -f update_heartbeat
export -f update_run_status
export -f update_run_pid
export -f update_run_current_task
export -f update_run_progress
export -f deregister_run
export -f list_runs
export -f is_run_stale
export -f clean_stale_runs
export -f acquire_claim
export -f release_claim
export -f update_claim_heartbeat

