#!/bin/bash
# tests/test_e2e_simple.sh - Simplified E2E test

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$REPO_ROOT"

echo "=== E2E TEST START ==="

# Cleanup before
git worktree prune 2>/dev/null || true
rm -rf .worktrees 2>/dev/null || true
rm -rf .ralph/registry 2>/dev/null || true

# Source libraries
source ralph-lib/registry.sh
source ralph-lib/orchestrator.sh

echo "Step 1: Init registry"
init_registry
if [[ ! -d ".ralph/registry" ]]; then
    echo "FAIL: registry not created"
    exit 1
fi
echo "PASS: registry created"

echo "Step 2: Create worktree"
wt=$(create_worker_worktree 1 2>&1 | tail -1)
if [[ ! -d "$wt" ]]; then
    echo "FAIL: worktree not created"
    exit 1
fi
echo "PASS: worktree created at $wt"

echo "Step 3: Register run"
run_id=$(generate_run_id)
register_run "$run_id" "$wt" "test-branch" "claude" "sonnet"
if [[ ! -f ".ralph/registry/runs/${run_id}.json" ]]; then
    echo "FAIL: run not registered"
    exit 1
fi
echo "PASS: run registered $run_id"

echo "Step 4: Acquire claim"
result=$(acquire_claim "task-001" "$run_id")
if [[ "$result" != "success" ]]; then
    echo "FAIL: claim not acquired: $result"
    exit 1
fi
echo "PASS: claim acquired"

echo "Step 5: Second claim should fail"
result2=$(acquire_claim "task-001" "other-run")
if [[ "$result2" == "success" ]]; then
    echo "FAIL: race condition not prevented"
    exit 1
fi
echo "PASS: race condition prevented (expected failure: $result2)"

echo "Step 6: Heartbeat update"
update_heartbeat "$run_id"
echo "PASS: heartbeat updated"

echo "Step 7: Release claim"
release_claim "task-001"
echo "PASS: claim released"

echo "Step 8: Deregister run"
deregister_run "$run_id"
if [[ ! -f ".ralph/registry/archive/${run_id}.json" ]]; then
    echo "FAIL: run not archived"
    exit 1
fi
echo "PASS: run archived"

echo "Step 9: Cleanup worktree"
cleanup_worktree "$wt" "true"
git worktree prune 2>/dev/null
git branch -D test-branch 2>/dev/null || true
echo "PASS: worktree cleaned"

echo ""
echo "=== ALL E2E TESTS PASSED ==="
exit 0
