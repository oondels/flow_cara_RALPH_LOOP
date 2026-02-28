#!/bin/bash
# tests/test_pid_detection.sh - Test PID detection mechanism specifically for WSL

green='\033[0;32m'
red='\033[0;31m'
nc='\033[0m'

echo "=== Testing PID Detection Mechanism ==="

# 1. Start a background process
sleep 100 &
bg_pid=$!
echo "Started background process with PID: $bg_pid"

# 2. Test if kill -0 detects it
if kill -0 "$bg_pid" 2>/dev/null; then
    echo -e "${green}✅ Success: kill -0 detected running process $bg_pid${nc}"
else
    echo -e "${red}❌ Failed: kill -0 did not detect running process $bg_pid${nc}"
    # Try alternative detection method (ps)
    if ps -p "$bg_pid" >/dev/null; then
        echo "   (However, 'ps -p' detected it. We might need to switch to ps)"
    fi
    exit 1
fi

# 3. Test detection of non-existent process
# Generate a PID that likely doesn't exist (pid max is usually 32768, pick larger or random unused)
fake_pid=99999
if ! kill -0 "$fake_pid" 2>/dev/null; then
    echo -e "${green}✅ Success: kill -0 correctly reported non-existent process $fake_pid${nc}"
else
    echo -e "${red}❌ Failed: kill -0 reported success for non-existent process $fake_pid${nc}"
    exit 1
fi

# 4. Integrate with Registry Logic simulation
echo ""
echo "=== Testing Registry Logic Simulation ==="

# Create mock run file
mkdir -p .ralph/registry/runs
run_file=".ralph/registry/runs/test-pid-run.json"

cat > "$run_file" <<EOF
{
  "run_id": "test-pid-run",
  "status": "in_progress",
  "pid": $bg_pid
}
EOF

# Simulate the check logic from ralph.sh
# Need to use jq for this test
if command -v jq >/dev/null; then
    check_pid=$(jq -r '.pid' "$run_file")
    if [[ -n "$check_pid" ]] && kill -0 "$check_pid" 2>/dev/null; then
        echo -e "${green}✅ Registry Check Logic: Successfully detected active run from JSON${nc}"
    else
        echo -e "${red}❌ Registry Check Logic: Failed to detect active run via JSON logic${nc}"
        exit 1
    fi
else
    echo "⚠️ jq not found, skipping registry simulation"
fi

# Cleanup
kill "$bg_pid" 2>/dev/null
rm -f "$run_file"

echo ""
echo "=== PID Detection Benchmark Complete ==="
exit 0
