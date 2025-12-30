#!/bin/bash
# ==============================================================================
# Unified iOS Robot Framework Test Runner
# ==============================================================================
# This script runs iOS tests on BrowserStack, LambdaTest, or Local device
#
# Usage:
#   ./run_unified_tests.sh browserstack          # Run iOS on BrowserStack
#   ./run_unified_tests.sh lambdatest            # Run iOS on LambdaTest
#   ./run_unified_tests.sh local                 # Run iOS on Local device
#   ./run_unified_tests.sh browserstack single   # Run single iteration only
#   ./run_unified_tests.sh lambdatest multiple   # Run multiple iterations only
#   ./run_unified_tests.sh browserstack parallel # Run with pabot (2 processes)
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
OUTPUT_DIR="$PROJECT_ROOT/results/unified"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default values
PLATFORM="${1:-browserstack}"
TEST_TYPE="${2:-all}"

# Create output directory
mkdir -p "$OUTPUT_DIR"

echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Unified iOS Robot Framework Test Runner${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "${CYAN}Platform:${NC}    $PLATFORM"
echo -e "${CYAN}Test Type:${NC}   $TEST_TYPE"
echo ""

# Show usage help
show_usage() {
    echo ""
    echo -e "${YELLOW}Usage:${NC}"
    echo "  $0 <platform> [test_type]"
    echo ""
    echo -e "${YELLOW}Platforms:${NC}"
    echo "  browserstack  - Run iOS tests on BrowserStack cloud"
    echo "  lambdatest    - Run iOS tests on LambdaTest cloud"
    echo "  local         - Run iOS tests on local device"
    echo ""
    echo -e "${YELLOW}Test Types:${NC}"
    echo "  all           - Run all tests (default)"
    echo "  single        - Run single iteration test only"
    echo "  multiple      - Run multiple iterations test only"
    echo "  parallel      - Run with pabot parallel execution"
    echo ""
    echo -e "${YELLOW}Examples:${NC}"
    echo "  $0 browserstack"
    echo "  $0 lambdatest single"
    echo "  $0 local"
    echo "  $0 browserstack parallel"
}

# Validate platform
case "$PLATFORM" in
    "browserstack"|"lambdatest"|"local")
        ;;
    "help"|"-h"|"--help")
        show_usage
        exit 0
        ;;
    *)
        echo -e "${RED}ERROR: Invalid platform '$PLATFORM'${NC}"
        show_usage
        exit 1
        ;;
esac

TEST_FILE="$SCRIPT_DIR/ios/UnifiedTestiOS.robot"

# Check if test file exists
if [ ! -f "$TEST_FILE" ]; then
    echo -e "${RED}ERROR: Test file not found: $TEST_FILE${NC}"
    exit 1
fi

echo -e "${YELLOW}Running iOS tests on ${PLATFORM}...${NC}"
echo ""

# Run tests based on test type
case "$TEST_TYPE" in
    "single")
        echo -e "${CYAN}Running single iteration test...${NC}"
        robot --outputdir "$OUTPUT_DIR" \
              --variable PLATFORM:$PLATFORM \
              --include single \
              --loglevel DEBUG \
              "$TEST_FILE"
        ;;
    "multiple")
        echo -e "${CYAN}Running multiple iterations test...${NC}"
        robot --outputdir "$OUTPUT_DIR" \
              --variable PLATFORM:$PLATFORM \
              --include multiple \
              --loglevel DEBUG \
              "$TEST_FILE"
        ;;
    "parallel")
        echo -e "${CYAN}Running tests in parallel with pabot...${NC}"
        pabot --processes 2 \
              --outputdir "$OUTPUT_DIR" \
              --variable PLATFORM:$PLATFORM \
              --loglevel DEBUG \
              "$TEST_FILE"
        ;;
    *)
        echo -e "${CYAN}Running all tests...${NC}"
        robot --outputdir "$OUTPUT_DIR" \
              --variable PLATFORM:$PLATFORM \
              --loglevel DEBUG \
              "$TEST_FILE"
        ;;
esac

EXIT_CODE=$?

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Test execution complete!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "${CYAN}Results:${NC} $OUTPUT_DIR"
echo ""

# List generated trace files
echo "Generated trace files:"
ls -la "$PROJECT_ROOT"/detailed_trace_*.txt 2>/dev/null | head -5 || echo "  No trace files found"
ls -la "$PROJECT_ROOT"/detailed_trace_*.csv 2>/dev/null | head -5 || echo "  No CSV trace files found"

exit $EXIT_CODE
