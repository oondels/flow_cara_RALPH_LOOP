# 🧪 Ralph Loop Test Suite

This directory contains the automated testing suite for the Ralph Autonomous Agent system. The suite covers core logic, parallel execution infrastructure, compliance validation, and advanced features like auto-merge conflict resolution.

## � How to Run

### Run All Tests (Recommended)
Use the master script to run all 11 test suites in sequence:
```bash
# Must be run from WSL
./tests/run_all_tests.sh
```

### Run Specific Test
```bash
./tests/test_merge_conflict.sh
```

---

## 📂 Test Categories

### 1. Core Logic & Compliance
These tests validate the fundamental behavior of the agent loop and adherence to project rules.

| Script | Description |
|--------|-------------|
| `test_lib_compliance.sh` | **Critical.** Validates if code follows `coding-principles.md` (no classes, no loops, etc.) and `AGENTS.md` triggers. |
| `test_early_exit.sh` | Checks if the agent stops early when `<promise>DONE</promise>` is detected. |
| `test_loop_control.sh` | Validates the state persistence engine (iteration counting, `loop_state.json`). |
| `test_claude_autoclose.sh` | Ensures the agent process terminates correctly with `--print` flag (prevents hangs). |
| `test_pid_detection.sh` | Validates OS-level process detection for the Dashboard. |

### 2. Parallel Infrastructure (Ralph Orchestrator)
Tests for the multi-agent capabilities, Git worktrees, and orchestration logic.

| Script | Description |
|--------|-------------|
| `test_parallel_ralph.sh` | Unit tests for Registry, Claims System, and Worktree creation/cleanup. |
| `test_e2e_simple.sh` | Basic End-to-End lifecycle: Register Run -> Claim Task -> Create Worktree -> Cleanup. |
| `test_e2e_workflow.sh` | Simulates a full multi-worker workflow, ensuring isolation between worktrees and race-condition prevention. |
| `test_integration.sh` | Full integration test of the Ralph Loop wrapper (ralph_core.sh). |
| `test_ralph_early_exit_integration.sh` | Integration test verifying the early exit mechanism in a full loop context. |

### 3. Advanced Features
Tests for complex, agentic behaviors.

| Script | Description |
|--------|-------------|
| `test_merge_conflict.sh` | **New.** Simulates a real Git merge conflict and verifies if the Orchestrator invokes the Agent to resolve it automatically. |

---

## �️ Testing Infrastructure

The tests use a robust set of helpers:
*   **Mocks:** We simulate the "Intelligence" (Claude/OpenCode) to ensure tests are deterministic and fast.
*   **Isolated Environments:** Most tests create temporary directories (`mktemp -d`) and git repos to avoid polluting the main repository.
*   **Cleanup Traps:** Scripts are designed to clean up worktrees and temp files even if they fail.

## � Status (Current)
*   **Total Suites:** 11
*   **Pass Rate:** 100%
*   **Verified Environment:** WSL (Windows Subsystem for Linux)
