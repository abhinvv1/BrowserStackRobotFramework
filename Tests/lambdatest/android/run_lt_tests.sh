#!/bin/bash
# ==============================================================================
# LambdaTest Robot Framework Test Runner
# ==============================================================================
# This script runs the LambdaTest Android tests using pabot for parallel execution
#
# Prerequisites:
# 1. Python 3.x with pip
# 2. Install dependencies: pip install robotframework robotframework-appiumlibrary robotframework-pabot
# 3. Set your LambdaTest credentials in LTVariables.robot or via environment variables
#
# Usage:
#   ./run_lt_tests.sh                    # Run all tests
#   ./run_lt_tests.sh single             # Run only single iteration test
#   ./run_lt_tests.sh multiple           # Run only multiple iteration test
#   ./run_lt_tests.sh parallel           # Run tests in parallel with pabot
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
OUTPUT_DIR="$PROJECT_ROOT/results/lambdatest"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}LambdaTest Robot Framework Test Runner${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Check if credentials are set
if grep -q "YOUR_LT_USERNAME" "$SCRIPT_DIR/../common/LTVariables.robot"; then
    echo -e "${RED}ERROR: LambdaTest credentials not set!${NC}"
    echo ""
    echo "Please update the following in Tests/lambdatest/common/LTVariables.robot:"
    echo "  - LT_USERNAME"
    echo "  - LT_ACCESS_KEY"
    echo "  - LT_APP_URL"
    echo ""
    echo "Or set environment variables:"
    echo "  export LT_USERNAME=your_username"
    echo "  export LT_ACCESS_KEY=your_access_key"
    echo "  export LT_APP_URL=your_app_hash_id"
    exit 1
fi

case "$1" in
    "single")
        echo -e "${YELLOW}Running single iteration test...${NC}"
        robot --outputdir "$OUTPUT_DIR" \
              --include single \
              --loglevel DEBUG \
              "$SCRIPT_DIR/AndroidTest.robot"
        ;;
    "multiple")
        echo -e "${YELLOW}Running multiple iteration test...${NC}"
        robot --outputdir "$OUTPUT_DIR" \
              --include multiple \
              --loglevel DEBUG \
              "$SCRIPT_DIR/AndroidTest.robot"
        ;;
    "parallel")
        echo -e "${YELLOW}Running tests in parallel with pabot...${NC}"
        pabot --processes 2 \
              --outputdir "$OUTPUT_DIR" \
              --loglevel DEBUG \
              "$SCRIPT_DIR/AndroidTest.robot"
        ;;
    *)
        echo -e "${YELLOW}Running all tests...${NC}"
        robot --outputdir "$OUTPUT_DIR" \
              --loglevel DEBUG \
              "$SCRIPT_DIR/AndroidTest.robot"
        ;;
esac

EXIT_CODE=$?

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Test execution complete!${NC}"
echo -e "${GREEN}Results: $OUTPUT_DIR${NC}"
echo -e "${GREEN}========================================${NC}"

# List generated trace files
echo ""
echo "Generated trace files:"
ls -la "$PROJECT_ROOT"/detailed_trace_*.txt 2>/dev/null || echo "  No trace files found in project root"
ls -la "$PROJECT_ROOT"/detailed_trace_*.csv 2>/dev/null || echo "  No CSV trace files found"

exit $EXIT_CODE
