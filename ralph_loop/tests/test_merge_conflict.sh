#!/bin/bash
# tests/test_merge_conflict.sh - Simulates a merge conflict and validates Agentic Resolution
# This test creates a temporary git repo, forces a conflict, and mocks an agent resolving it.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REAL_REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}    ⚔️  TEST: Merge Conflict Auto-Resolution (Mocked)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

# 1. Setup Isolated Environment
TEST_DIR=$(mktemp -d)
echo -e "${YELLOW}📦 Creating isolated test environment in: $TEST_DIR${NC}"

# Setup directory structure
mkdir -p "$TEST_DIR/ralph-lib"
mkdir -p "$TEST_DIR/.ralph/registry/runs"
mkdir -p "$TEST_DIR/.ralph/registry/archive"
mkdir -p "$TEST_DIR/.worktrees"

# Copy necessary scripts
cp "$REAL_REPO_ROOT/ralph-lib/orchestrator.sh" "$TEST_DIR/ralph-lib/"
cp "$REAL_REPO_ROOT/ralph-lib/registry.sh" "$TEST_DIR/ralph-lib/"
cp "$REAL_REPO_ROOT/RALPH.md" "$TEST_DIR/" 2>/dev/null || echo "Fake Constitution" > "$TEST_DIR/RALPH.md"

# Create Mock Agent (fake claude)
mkdir -p "$TEST_DIR/bin"
cat > "$TEST_DIR/bin/claude" << 'EOF'
#!/bin/bash
# Mock Claude Agent that "resolves" conflicts
input=$(cat)

if echo "$input" | grep -q "CONFLICT RESOLUTION TASK"; then
    echo "🤖 MOCK AGENT: Detecting conflict..." >&2
    
    # Simulate intelligent resolution: Reads the conflicted file and fixes it
    # We know the specific file 'conflict.txt' in this test context
    if [[ -f "conflict.txt" ]]; then
        echo "RESOLVED CONTENT (A+B)" > conflict.txt
        echo "🤖 MOCK AGENT: Conflict resolved in conflict.txt" >&2
        
        # Simulate agent committing (as requested by prompt)
        git add conflict.txt
        git commit -m "resolve: merge conflicts for mock-run" >&2
        echo "🤖 MOCK AGENT: Commit created." >&2
    fi
    echo "Agent execution completed successfully."
else
    echo "Unknown task"
fi
EOF
chmod +x "$TEST_DIR/bin/claude"

# Add mock bin to PATH
export PATH="$TEST_DIR/bin:$PATH"

# 2. Setup Git Repo & Conflict
cd "$TEST_DIR"
git init > /dev/null
git config user.email "test@ralph.ai"
git config user.name "Ralph Test"

# Commit 1: Base
echo "Base Content" > conflict.txt
git add conflict.txt
git commit -m "feat: base content" > /dev/null

# Create Target Branch (Main logic)
git checkout -b main > /dev/null

# Commit 2: Main updates file
echo "Content from MAIN" > conflict.txt
git commit -am "update: main changes" > /dev/null

# Create Feature Branch (The 'run') and create conflict
git checkout -b feature/run-1 HEAD~1 > /dev/null
echo "Content from WORKER" > conflict.txt
git commit -am "update: worker changes" > /dev/null

echo -e "${GREEN}✓ Git Conflict Scenario Created${NC}"
echo "  - main: Content from MAIN"
echo "  - feature/run-1: Content from WORKER"
echo ""

# 3. Register the Run
source ralph-lib/registry.sh
init_registry

# Manually create the run JSON to bypass worktree creation for this specific test
# We claim we are in a 'ready_for_merge' state
cat > ".ralph/registry/runs/run-001.json" <<EOF
{
  "run_id": "run-001",
  "branch_name": "feature/run-1",
  "worktree_path": "$TEST_DIR",
  "merge_target_branch": "main",
  "engine": "claude",
  "model": "test-model",
  "status": "ready_for_merge"
}
EOF

echo -e "${YELLOW}🚀 Triggering Merge Resolution...${NC}"

# Source Orchestrator directly
# We need to hack SCRIPT_DIR to point to our test dir for the source to work relatively if internal sourcing exists
# But we already copied files. We need to override REPO_ROOT logic in source if possible
# orchestrator.sh calculates REPO_ROOT from BASH_SOURCE, so it should work fine inside TEST_DIR

# Run the merge function
source ralph-lib/orchestrator.sh

# Capture output of merge
output=$(merge_ready_runs 2>&1)
echo "$output" | sed 's/^/  /'

echo ""
echo -e "${YELLOW}🔍 Verifying Results...${NC}"

# 4. Validations

# Check 1: Was the run marked as merged?
status=$(jq -r '.status' ".ralph/registry/runs/run-001.json")
if [[ "$status" == "merged" ]]; then
    echo -e "${GREEN}✓ Run status updated to 'merged'${NC}"
else
    echo -e "${RED}✗ Run status is '$status' (expected 'merged')${NC}"
    EXIT_CODE=1
fi

# Check 2: Did the merge actually happen?
# We should be on main now (orchestrator switches context to REPO_ROOT which is TEST_DIR here)
current_branch=$(git branch --show-current)
if [[ "$current_branch" != "main" ]]; then
     # Orchestrator might stick to main
    git checkout main >/dev/null 2>&1
fi

file_content=$(cat conflict.txt)
if [[ "$file_content" == "RESOLVED CONTENT (A+B)" ]]; then
    echo -e "${GREEN}✓ File content matches resolved version${NC}"
else
    echo -e "${RED}✗ File content is incorrect:${NC}"
    echo "$file_content"
    EXIT_CODE=1
fi

# Check 3: Git Log
last_commit=$(git log -1 --pretty=%s)
if [[ "$last_commit" == *"resolve: merge conflicts"* ]]; then
     echo -e "${GREEN}✓ Commit message confirms agent resolution${NC}"
else
     echo -e "${RED}✗ Last commit message unexpected: $last_commit${NC}"
     EXIT_CODE=1
fi

echo ""
if [[ "$EXIT_CODE" == "1" ]]; then
    echo -e "${RED}❌ TEST FAILED${NC}"
    exit 1
else
    echo -e "${GREEN}🎉 TEST PASSED: Conflict auto-resolved by Agent${NC}"
    exit 0
fi
