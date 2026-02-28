#!/bin/bash
# tests/test_parallel_ralph.sh - Test suite for parallel Ralph (updated)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

test_start() {
    echo -e "${BLUE}━━━ TEST: $1 ━━━${NC}"
    TESTS_RUN=$((TESTS_RUN + 1))
}

test_pass() {
    echo -e "${GREEN}✅ PASS${NC}\n"
    TESTS_PASSED=$((TESTS_PASSED + 1))
}

test_fail() {
    echo -e "${RED}❌ FAIL: $1${NC}\n"
    TESTS_FAILED=$((TESTS_FAILED + 1))
}

initial_cleanup() {
    echo -e "${YELLOW}Initial cleanup...${NC}"
    cd "$REPO_ROOT"
    
    git worktree list | tail -n +2 | awk '{print $1}' | while read wt; do
        git worktree remove "$wt" --force 2>/dev/null || true
    done
    
    git worktree prune 2>/dev/null || true
    rm -rf .worktrees 2>/dev/null || true
    rm -rf .ralph/registry 2>/dev/null || true
    git branch -D $(git branch | grep 'ralph/worker') 2>/dev/null || true
    
    echo -e "${GREEN}Initial cleanup complete${NC}\n"
}

final_cleanup() {
    echo -e "\n${YELLOW}Final cleanup...${NC}"
    cd "$REPO_ROOT"
    
    git worktree list | tail -n +2 | awk '{print $1}' | while read wt; do
        git worktree remove "$wt" --force 2>/dev/null || true
    done
    
    git worktree prune 2>/dev/null || true
    rm -rf .worktrees 2>/dev/null || true
    rm -rf .ralph/registry 2>/dev/null || true
    git branch -D $(git branch | grep 'ralph/worker') 2>/dev/null || true
    
    echo -e "${GREEN}Final cleanup complete${NC}"
}

trap final_cleanup EXIT

# ============================================================================
# TEST 1: Registry Functions
# ============================================================================
test_registry() {
    test_start "Registry Functions"
    
    cd "$REPO_ROOT"
    source ralph-lib/registry.sh
    
    init_registry
    
    if [[ ! -d ".ralph/registry/runs" ]]; then
        test_fail "Registry init failed"
        return
    fi
    
    local run_id=$(generate_run_id)
    
    if [[ ! "$run_id" =~ ^ralph-[0-9]{8}-[0-9]{6}-[a-f0-9]{4}$ ]]; then
        test_fail "Invalid run ID: $run_id"
        return
    fi
    
    register_run "$run_id" "/tmp/test" "test-branch" "claude" "sonnet"
    
    if [[ ! -f ".ralph/registry/runs/${run_id}.json" ]]; then
        test_fail "Run not registered"
        return
    fi
    
    # Test update_run_pid
    update_run_pid "$run_id" "12345"
    local stored_pid=$(jq -r '.pid' ".ralph/registry/runs/${run_id}.json")
    if [[ "$stored_pid" != "12345" ]]; then
        test_fail "PID not updated: $stored_pid"
        return
    fi
    
    # Test update_run_current_task
    update_run_current_task "$run_id" "implement-api"
    local stored_task=$(jq -r '.current_task' ".ralph/registry/runs/${run_id}.json")
    if [[ "$stored_task" != "implement-api" ]]; then
        test_fail "Current task not updated"
        return
    fi
    
    # Test update_run_progress
    update_run_progress "$run_id" "3/10"
    local stored_progress=$(jq -r '.progress' ".ralph/registry/runs/${run_id}.json")
    if [[ "$stored_progress" != "3/10" ]]; then
        test_fail "Progress not updated"
        return
    fi
    
    local runs=$(list_runs)
    if [[ ! "$runs" == *"$run_id"* ]]; then
        test_fail "Run not in list"
        return
    fi
    
    deregister_run "$run_id"
    
    if [[ ! -f ".ralph/registry/archive/${run_id}.json" ]]; then
        test_fail "Run not archived"
        return
    fi
    
    test_pass
}

# ============================================================================
# TEST 2: Claim System
# ============================================================================
test_claims() {
    test_start "Claim System"
    
    cd "$REPO_ROOT"
    source ralph-lib/registry.sh
    
    init_registry
    
    local result=$(acquire_claim "task-1" "run-1")
    
    if [[ "$result" != "success" ]]; then
        test_fail "Claim acquisition failed"
        return
    fi
    
    local result2=$(acquire_claim "task-1" "run-2")
    
    if [[ "$result2" == "success" ]]; then
        test_fail "Race condition not prevented"
        return
    fi
    
    release_claim "task-1"
    
    local result3=$(acquire_claim "task-1" "run-2")
    
    if [[ "$result3" != "success" ]]; then
        test_fail "Re-acquisition failed"
        return
    fi
    
    release_claim "task-1"
    
    test_pass
}

# ============================================================================
# TEST 3: Worktree Creation
# ============================================================================
test_worktree() {
    test_start "Worktree Creation"
    
    cd "$REPO_ROOT"
    source ralph-lib/registry.sh
    source ralph-lib/orchestrator.sh
    
    git worktree prune 2>/dev/null || true
    
    local worktree_path=$(create_worker_worktree 1 2>&1 | tail -1)
    
    if [[ -z "$worktree_path" ]] || [[ ! -d "$worktree_path" ]]; then
        test_fail "Worktree not created at: $worktree_path"
        return
    fi
    
    # Test isolation
    echo "test" > "$worktree_path/test.txt"
    
    if [[ -f "$REPO_ROOT/test.txt" ]]; then
        test_fail "Not isolated"
        cleanup_worktree "$worktree_path" "true"
        return
    fi
    
    cleanup_worktree "$worktree_path" "true"
    
    if [[ -d "$worktree_path" ]]; then
        test_fail "Cleanup failed"
        return
    fi
    
    test_pass
}

# ============================================================================
# TEST 4: Dashboard
# ============================================================================
test_dashboard() {
    test_start "Dashboard"
    
    cd "$REPO_ROOT"
    source ralph-lib/registry.sh
    source ralph-lib/orchestrator.sh
    
    init_registry
    
    register_run "test-run-1" "/tmp/wt1" "branch1" "claude" "sonnet"
    update_run_pid "test-run-1" "9999"
    update_run_current_task "test-run-1" "my-task"
    update_run_progress "test-run-1" "5/10"
    
    local output=$(show_dashboard 2>&1)
    
    if [[ ! "$output" =~ "RALPH" ]]; then
        test_fail "Dashboard header missing"
        return
    fi
    
    deregister_run "test-run-1"
    
    test_pass
}

# ============================================================================
# TEST 5: CLI Parsing
# ============================================================================
test_cli() {
    test_start "CLI Help"
    
    cd "$REPO_ROOT"
    
    local help_output=$(bash ralph.sh --help 2>&1)
    
    if [[ ! "$help_output" =~ "dashboard" ]]; then
        test_fail "Help not showing dashboard option"
        return
    fi
    
    test_pass
}

# ============================================================================
# Main
# ============================================================================
main() {
    echo -e "${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE} PARALLEL RALPH TEST SUITE${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}\n"
    
    initial_cleanup
    
    test_registry
    test_claims
    test_worktree
    test_dashboard
    test_cli
    
    echo -e "${BLUE}════════════════════════════════════════${NC}"
    echo -e "${BLUE} RESULTS${NC}"
    echo -e "${BLUE}════════════════════════════════════════${NC}"
    echo "Total: $TESTS_RUN"
    echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
    
    if [[ $TESTS_FAILED -gt 0 ]]; then
        echo -e "${RED}Failed: $TESTS_FAILED${NC}\n"
        exit 1
    else
        echo -e "${GREEN}Failed: 0${NC}\n"
        echo -e "${GREEN}✅ ALL TESTS PASSED${NC}"
        exit 0
    fi
}

main
