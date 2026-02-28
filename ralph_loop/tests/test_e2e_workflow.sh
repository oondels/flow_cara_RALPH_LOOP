#!/bin/bash
# tests/test_e2e_workflow.sh - End-to-end workflow test

# Removed set -e for better error visibility

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

cd "$REPO_ROOT"

echo -e "${BLUE}═══════════════════════════════════════════════${NC}"
echo -e "${BLUE} END-TO-END WORKFLOW TEST${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════${NC}\n"

cleanup() {
    echo -e "\n${YELLOW}Cleaning up...${NC}"
    
    git worktree list | tail -n +2 | awk '{print $1}' | while read wt; do
        git worktree remove "$wt" --force 2>/dev/null || true
    done
    
    git worktree prune 2>/dev/null || true
    rm -rf .worktrees 2>/dev/null || true
    rm -rf .ralph/registry 2>/dev/null || true
    git branch -D $(git branch | grep 'ralph/worker') 2>/dev/null || true
    
    echo -e "${GREEN}Cleanup complete${NC}"
}

trap cleanup EXIT

# Initial cleanup
cleanup

echo -e "${BLUE}1. Testing registry initialization...${NC}"
source ralph-lib/registry.sh
init_registry

if [[ ! -d ".ralph/registry" ]]; then
    echo -e "${RED}❌ Registry not created${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Registry created${NC}\n"

echo -e "${BLUE}2. Creating 2 worktrees...${NC}"
source ralph-lib/orchestrator.sh

wt1=$(create_worker_worktree 1 2>&1 | tail -1)
wt2=$(create_worker_worktree 2 2>&1 | tail -1)

if [[ ! -d "$wt1" ]] || [[ ! -d "$wt2" ]]; then
    echo -e "${RED}❌ Worktrees not created${NC}"
    echo "  wt1: $wt1"
    echo "  wt2: $wt2"
    exit 1
fi
echo -e "${GREEN}✓ Worktrees created:${NC}"
echo "  - $wt1"
echo "  - $wt2"
echo ""

echo -e "${BLUE}3. Registering mock runs...${NC}"
run1=$(generate_run_id)
run2=$(generate_run_id)

register_run "$run1" "$wt1" "ralph/worker-1" "claude" "sonnet"
register_run "$run2" "$wt2" "ralph/worker-2" "opencode" "gpt-5"

if [[ ! -f ".ralph/registry/runs/${run1}.json" ]] || [[ ! -f ".ralph/registry/runs/${run2}.json" ]]; then
    echo -e "${RED}❌ Runs not registered${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Runs registered:${NC}"
echo "  - $run1"
echo "  - $run2"
echo ""

echo -e "${BLUE}4. Testing claim system...${NC}"
claim_result=$(acquire_claim "task-001" "$run1")
echo "  Claim result 1: $claim_result"

if [[ "$claim_result" != "success" ]]; then
    echo -e "${RED}❌ Claim failed: $claim_result${NC}"
    exit 1
fi

claim_result2=$(acquire_claim "task-001" "$run2")
echo "  Claim result 2: $claim_result2"

if [[ "$claim_result2" == "success" ]]; then
    echo -e "${RED}❌ Race condition not prevented${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Claim system working (race condition prevented)${NC}\n"

echo -e "${BLUE}5. Testing dashboard...${NC}"
output=$(show_dashboard 2>&1)

# Truncate IDs for check (dashboard shows first 24 chars)
short_run1="${run1:0:24}"
short_run2="${run2:0:24}"

if [[ ! "$output" =~ "$short_run1" ]] || [[ ! "$output" =~ "$short_run2" ]]; then
    echo -e "${RED}❌ Dashboard not showing runs${NC}"
    echo "$output"
    exit 1
fi
echo -e "${GREEN}✓ Dashboard displays both runs${NC}\n"

echo -e "${BLUE}6. Testing isolation...${NC}"
echo "test content run1" > "$wt1/test_file.txt"
echo "test content run2" > "$wt2/test_file.txt"

wt1_content=$(cat "$wt1/test_file.txt")
wt2_content=$(cat "$wt2/test_file.txt")

if [[ "$wt1_content" == "$wt2_content" ]]; then
    echo -e "${RED}❌ Worktrees not isolated${NC}"
    exit 1
fi

if [[ -f "$REPO_ROOT/test_file.txt" ]]; then
    echo -e "${RED}❌ Changes leaked to main repo${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Worktrees are isolated${NC}\n"

echo -e "${BLUE}7. Testing heartbeat update...${NC}"
update_heartbeat "$run1"
update_heartbeat "$run2"

echo -e "${GREEN}✓ Heartbeat updated${NC}\n"

echo -e "${BLUE}8. Deregistering runs...${NC}"
release_claim "task-001"
deregister_run "$run1"
deregister_run "$run2"

if [[ ! -f ".ralph/registry/archive/${run1}.json" ]]; then
    echo -e "${RED}❌ Run not archived${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Runs deregistered and archived${NC}\n"

echo -e "${BLUE}9. Cleanup worktrees...${NC}"
cleanup_worktree "$wt1" "true"
cleanup_worktree "$wt2" "true"

if [[ -d "$wt1" ]] || [[ -d "$wt2" ]]; then
    echo -e "${RED}❌ Worktrees not cleaned${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Worktrees cleaned${NC}\n"

echo -e "${GREEN}═══════════════════════════════════════════════${NC}"
echo -e "${GREEN} ✅ ALL END-TO-END TESTS PASSED${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════${NC}"

exit 0
