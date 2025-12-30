#!/bin/bash
# BrowserStack SDK Robot Framework iOS Test Runner
# Usage: ./run.sh

echo "=================================================="
echo "BrowserStack SDK - Robot Framework iOS Test"
echo "=================================================="

# Check if credentials are set
if [ -z "$BROWSERSTACK_USERNAME" ]; then
    echo ""
    echo "ERROR: BROWSERSTACK_USERNAME is not set!"
    echo "Please set it with: export BROWSERSTACK_USERNAME=\"your_username\""
    exit 1
fi

if [ -z "$BROWSERSTACK_ACCESS_KEY" ]; then
    echo ""
    echo "ERROR: BROWSERSTACK_ACCESS_KEY is not set!"
    echo "Please set it with: export BROWSERSTACK_ACCESS_KEY=\"your_access_key\""
    exit 1
fi

echo ""
echo "BrowserStack Username: $BROWSERSTACK_USERNAME"
echo "Config File: tests/ios/config/browserstack.yml"
echo ""

# Set config file
export BROWSERSTACK_CONFIG_FILE="tests/ios/config/browserstack.yml"

# Create results directory
mkdir -p results

# Run test
echo "Starting test execution..."
echo ""
browserstack-sdk robot --outputdir ./results tests/ios/SingleTestiOS.robot

echo ""
echo "=================================================="
echo "Test execution complete!"
echo "=================================================="
echo ""
echo "Results available at:"
echo "  - Robot Framework: ./results/report.html"
echo "  - BrowserStack: https://app-automate.browserstack.com/dashboard"
echo ""
