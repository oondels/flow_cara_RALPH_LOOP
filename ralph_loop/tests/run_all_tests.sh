#!/bin/bash
# tests/run_all_tests.sh - Run all tests automatically
# Includes legacy tests and new Parallel Ralph tests

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

FAILED=0
PASSED=0

# Auto-fix CRLF just in case
if grep -q $'\r' "$0" 2>/dev/null; then sed -i 's/\r$//' "$0" 2>/dev/null || true; exec "$0" "$@"; fi

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}    🧪 RALPH LOOP - MASTER TEST SUITE${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

# Find all .sh files in tests/ that start with test_
for test_file in "$SCRIPT_DIR"/test_*.sh; do
    [ -e "$test_file" ] || continue
    test_name=$(basename "$test_file")
    
    echo -e "${BLUE}▶ Running $test_name...${NC}"
    
    # Run test in a subshell to isolate environments
    if (bash "$test_file"); then
        echo -e "${GREEN}✓ PASS: $test_name${NC}"
        ((PASSED++))
    else
        echo -e "${RED}❌ FAIL: $test_name${NC}"
        ((FAILED++))
    fi
    echo -e "---------------------------------------------------\n"
done

echo -e "${BLUE}📊 Summary:${NC}"
echo -e "${GREEN}Passed: $PASSED${NC}"
if [[ $FAILED -gt 0 ]]; then
    echo -e "${RED}Failed: $FAILED${NC}"
    echo -e "${RED}❌ FALHA! Alguns testes falharam.${NC}"
    exit 1
else
    echo -e "${GREEN}Failed: $FAILED${NC}"
    echo -e "${GREEN}🎉 SUCESSO! Todos os testes passaram!${NC}"
    exit 0
fi
