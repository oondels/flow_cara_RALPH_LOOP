#!/bin/bash
# ralph-lib/orchestrator.sh - Orchestration logic for parallel Ralph instances

if grep -q $'\r' "$0" 2>/dev/null; then sed -i 's/\r$//' "$0" 2>/dev/null || true; exec "$0" "$@"; fi

source "$(dirname "${BASH_SOURCE[0]}")/registry.sh"

WORKTREE_ROOT="${WORKTREE_ROOT:-.worktrees}"

# Create a worktree for parallel execution
# Args: index, base_branch
# Create a worktree for parallel execution (Robust Version)
# Args: index, base_branch
create_worker_worktree() {
    local index="$1"
    local base_branch="${2:-$(git branch --show-current)}"
    local worktree_dir="$REPO_ROOT/$WORKTREE_ROOT/ralph-$index"
    local branch_name="ralph/worker-$index"
    
    # 1. Check if directory exists and is valid
    if [[ -d "$worktree_dir" ]]; then
        # Check if it's a valid git worktree
        if [[ -f "$worktree_dir/.git" ]]; then
            echo "Reusing existing worktree: $worktree_dir" >&2
            echo "$worktree_dir"
            return 0
        else
            # Invalid directory, clean it up
            echo "WARNING: Found corrupt worktree dir, cleaning: $worktree_dir" >&2
            rm -rf "$worktree_dir"
        fi
    fi
    
    mkdir -p "$REPO_ROOT/$WORKTREE_ROOT"

    # 2. Try to create worktree
    if git worktree add "$worktree_dir" -b "$branch_name" "$base_branch" 2>/dev/null; then
        echo "$worktree_dir"
        return 0
    fi

    # 3. FAILURE HANDLING (Self-Healing)
    echo "First attempt failed. Engaging self-healing protocols..." >&2

    # A. Prune zombie worktrees
    git worktree prune >&2

    # B. Force delete the branch if it exists (it's likely stale)
    if git show-ref --verify --quiet "refs/heads/$branch_name"; then
        echo "Removing stale branch: $branch_name" >&2
        git branch -D "$branch_name" >&2
    fi

    # C. Force remove directory if it reappeared
    rm -rf "$worktree_dir"

    # 4. Retry
    if git worktree add "$worktree_dir" -b "$branch_name" "$base_branch" 2>/dev/null; then
        echo "Success after cleanup." >&2
        echo "$worktree_dir"
        return 0
    else
        echo "ERROR: Failed to create worktree even after cleanup." >&2
        return 1
    fi
}

# Remove a worktree (only if merged and clean)
cleanup_worktree() {
    local worktree_path="$1"
    local force="${2:-false}"
    
    if [[ ! -d "$worktree_path" ]]; then
        return 0
    fi
    
    if [[ "$force" != "true" ]]; then
        # Check if worktree is clean
        cd "$worktree_path" || return 1
        if [[ -n "$(git status --porcelain)" ]]; then
            echo "WARNING: Worktree has uncommitted changes: $worktree_path" >&2
            return 1
        fi
    fi
    
    git worktree remove "$worktree_path" --force 2>/dev/null || rm -rf "$worktree_path"
}

# Launch N parallel workers
launch_parallel_workers() {
    local num_instances="$1"
    local engine="$2"
    local model="$3"
    local base_branch=$(git branch --show-current)
    
    echo "🚀 Launching $num_instances parallel Ralph workers..."
    echo "   Engine: $engine"
    echo "   Model: $model"
    echo "   Base branch: $base_branch"
    echo ""
    
    local run_ids=()
    
    for i in $(seq 1 "$num_instances"); do
        echo "Creating worker $i/$num_instances..."
        
        # Create worktree
        local worktree_path=$(create_worker_worktree "$i" "$base_branch")
        if [[ -z "$worktree_path" ]]; then
            echo "ERROR: Failed to create worktree for worker $i" >&2
            continue
        fi
        
        # Generate run ID
        local run_id=$(generate_run_id)
        local branch_name=$(cd "$worktree_path" && git branch --show-current)
        
        # Register run
        register_run "$run_id" "$worktree_path" "$branch_name" "$engine" "$model"
        
        # Launch worker in background
        (
            cd "$worktree_path" || exit 1
            "$REPO_ROOT/ralph.sh" --worker --run-id "$run_id" --engine "$engine" --model "$model" &
        ) &
        
        run_ids+=("$run_id")
        echo "✓ Worker $i started: $run_id (PID: $!)"
        echo ""
    done
    
    echo "✅ All workers launched!"
    echo ""
    echo "Monitor with: ./ralph.sh --dashboard"
}

# Display dashboard of active runs
show_dashboard() {
    # Don't clear in non-interactive mode
    if [[ -t 1 ]]; then
        clear
    fi
    echo "════════════════════════════════════════════════════════════════"
    echo " 📊 RALPH PARALLEL DASHBOARD"
    echo "════════════════════════════════════════════════════════════════"
    echo ""
    
    local runs=$(list_runs)
    
    if [[ -z "$runs" ]]; then
        echo "No active runs."
        echo ""
        return 0
    fi
    
    printf "%-25s %-15s %-30s %-15s\n" "RUN ID" "STATUS" "BRANCH" "ENGINE/MODEL"
    echo "────────────────────────────────────────────────────────────────"
    
    while IFS='|' read -r run_id status worktree branch engine model started pid; do
        local display_id="${run_id:0:24}"
        local display_branch="${branch:0:29}"
        local display_engine="${engine}/${model}"
        display_engine="${display_engine:0:14}"
        
        printf "%-25s %-15s %-30s %-15s\n" "$display_id" "$status" "$display_branch" "$display_engine"
    done <<< "$runs"
    
    echo ""
    echo "Commands:"
    echo "  ./ralph.sh --open <run_id>  - View logs"
    echo "  ./ralph.sh --clean-stale    - Clean stale runs"
    echo ""
}

# Open logs for a specific run
open_run_logs() {
    local run_id="$1"
    local run_file="$RUNS_DIR/${run_id}.json"
    
    if [[ ! -f "$run_file" ]]; then
        echo "ERROR: Run not found: $run_id" >&2
        return 1
    fi
    
    if ! command -v jq &>/dev/null; then
        echo "ERROR: jq required for this operation" >&2
        return 1
    fi
    
    local log_dir=$(jq -r '.log_dir' "$run_file")
    local metrics_dir=$(jq -r '.metrics_dir' "$run_file")
    local state_file=$(jq -r '.state_file' "$run_file")
    
    echo "Run: $run_id"
    echo "Log directory: $log_dir"
    echo "Metrics directory: $metrics_dir"
    echo "State file: $state_file"
    echo ""
    
    if [[ -f "$state_file" ]]; then
        echo "=== State ==="
        cat "$state_file"
        echo ""
    fi
    
    if [[ -d "$metrics_dir" ]]; then
        echo "=== Metrics Files ==="
        ls -lh "$metrics_dir"
    fi
}

# Attempt to merge ready runs
merge_ready_runs() {
    init_registry
    
    local max_attempts="${RALPH_MAX_CONFLICT_RESOLUTION_ATTEMPTS:-3}"
    
    for run_file in "$RUNS_DIR"/*.json; do
        [[ -e "$run_file" ]] || continue
        
        if ! command -v jq &>/dev/null; then
            continue
        fi
        
        local status=$(jq -r '.status' "$run_file")
        local run_id=$(jq -r '.run_id' "$run_file")
        
        if [[ "$status" != "ready_for_merge" ]]; then
            continue
        fi
        
        echo "Attempting merge for: $run_id"
        
        local worktree_path=$(jq -r '.worktree_path' "$run_file")
        local branch_name=$(jq -r '.branch_name' "$run_file")
        local merge_target=$(jq -r '.merge_target_branch' "$run_file")
        local engine=$(jq -r '.engine' "$run_file")
        local model=$(jq -r '.model' "$run_file")
        
        # Switch to base repo
        cd "$REPO_ROOT" || continue
        
        # Ensure we are on the target branch
        if ! git checkout "$merge_target" 2>/dev/null; then
            echo "Error: Could not checkout target branch $merge_target"
            continue
        fi
        
        # Check for conflicts
        update_run_status "$run_id" "merge_in_progress"
        
        if git merge --no-commit --no-ff "$branch_name" 2>/dev/null; then
            # No conflicts, complete merge
            git commit -m "merge: $run_id into $merge_target"
            update_run_status "$run_id" "merged"
            echo "✓ Merged successfully: $run_id"
        else
            # Conflicts detected - invoke agent resolution
            git merge --abort 2>/dev/null
            update_run_status "$run_id" "resolving_conflicts"
            echo "⚠ Conflicts detected for: $run_id"
            
            local attempt=0
            local resolved=false
            
            while [[ $attempt -lt $max_attempts ]] && [[ "$resolved" == "false" ]]; do
                attempt=$((attempt + 1))
                echo "  Resolution attempt $attempt/$max_attempts..."
                
                # Start merge again to get conflicts
                cd "$REPO_ROOT"
                git merge --no-commit --no-ff "$branch_name" 2>/dev/null || true
                
                # Get conflict files
                local conflict_files=$(git diff --name-only --diff-filter=U 2>/dev/null)
                
                if [[ -z "$conflict_files" ]]; then
                    echo "  No conflicts detected, completing merge..."
                    git commit -m "merge: $run_id into $merge_target"
                    update_run_status "$run_id" "merged"
                    resolved=true
                    break
                fi
                
                # Create conflict resolution prompt
                local prompt_file="$worktree_path/.ralph_conflict_resolution_prompt.md"
                
                cat > "$prompt_file" <<CONFLICT_PROMPT
--- SYSTEM PROMPT ---
$(cat "$REPO_ROOT/RALPH.md" 2>/dev/null || echo "No RALPH.md found")

--- CONFLICT RESOLUTION TASK ---
You are resolving merge conflicts for run: $run_id
Branch: $branch_name -> $merge_target

Conflict files detected:
$conflict_files

Your objective:
1. Analyze the conflicts in each file
2. Understand the intent of both versions (your changes vs $merge_target)
3. Apply semantic merge resolution (preserve both intents when possible)
4. Ensure no functionality is lost
5. Run any relevant tests to validate the merge
6. Stage all resolved files and commit with message: "resolve: merge conflicts for $run_id"

--- CONFLICT DETAILS ---
$(git diff 2>/dev/null)

--- EXECUTION DIRECTIVES ---
1. Review conflict markers (<<<<<<< ======= >>>>>>>)
2. Understand the semantic intent of both versions
3. Resolve each conflict by editing the files
4. Stage resolved files with: git add <file>
5. Commit with the specified message
6. Execute /quit when done

DO NOT ask for approval. You have full autonomy.
RESOLVE the conflicts intelligently and commit.
CONFLICT_PROMPT

                # Invoke agent (using claude as default for conflict resolution)
                echo "  Invoking agent for conflict resolution..."
                
                cd "$REPO_ROOT"
                
                if [[ "$engine" == "claude" ]]; then
                    cat "$prompt_file" | claude --model "$model" --dangerously-skip-permissions --print 2>&1 | tail -20
                elif [[ "$engine" == "opencode" ]]; then
                    opencode run --model "$model" --file "$prompt_file" -- "Resolve the merge conflicts" 2>&1 | tail -20
                else
                    # Fallback to claude
                    cat "$prompt_file" | claude --dangerously-skip-permissions --print 2>&1 | tail -20
                fi
                
                # Check if conflicts were resolved
                local remaining=$(git diff --name-only --diff-filter=U 2>/dev/null)
                
                if [[ -z "$remaining" ]]; then
                    # Check if there's a commit
                    local last_msg=$(git log -1 --pretty=%s 2>/dev/null)
                    if [[ "$last_msg" == *"resolve"* ]] || [[ "$last_msg" == *"merge"* ]]; then
                        echo "  ✓ Agent resolved conflicts successfully"
                        update_run_status "$run_id" "merged"
                        resolved=true
                    else
                        # Agent edited but didn't commit, complete it
                        git add -A
                        git commit -m "resolve: merge conflicts for $run_id (auto-completed)"
                        update_run_status "$run_id" "merged"
                        resolved=true
                    fi
                else
                    echo "  ✗ Conflicts remain after resolution attempt"
                    git merge --abort 2>/dev/null
                fi
                
                rm -f "$prompt_file"
            done
            
            if [[ "$resolved" == "false" ]]; then
                update_run_status "$run_id" "blocked"
                echo "⚠ Marked as blocked after $max_attempts attempts"
                echo "  Manual resolution required in: $worktree_path"
                
                # Save conflict info for manual resolution
                mkdir -p "$CONFLICTS_DIR"
                cat > "$CONFLICTS_DIR/${run_id}.md" <<CONFLICT_INFO
# Merge Conflict: $run_id

## Branch
$branch_name -> $merge_target

## Worktree
$worktree_path

## Resolution Attempts
$max_attempts attempts failed

## Instructions
1. cd $worktree_path
2. git merge $merge_target
3. Resolve conflicts manually
4. git add . && git commit -m "resolve: manual merge for $run_id"
5. ./ralph.sh --retry-merge $run_id
CONFLICT_INFO
            fi
        fi
        
        echo ""
    done
}

export -f create_worker_worktree
export -f cleanup_worktree
export -f launch_parallel_workers
export -f show_dashboard
export -f open_run_logs
export -f merge_ready_runs
