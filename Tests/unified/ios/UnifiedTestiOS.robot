*** Settings ***
Documentation    Unified iOS Test Suite - Supports BrowserStack, LambdaTest, and Local execution
...
...              Based on base_test_ios.py - AWS Device Farm Sample App test
...
...              Usage:
...              BrowserStack: robot --variable PLATFORM:browserstack Tests/unified/ios/UnifiedTestiOS.robot
...              LambdaTest:   robot --variable PLATFORM:lambdatest Tests/unified/ios/UnifiedTestiOS.robot
...              Local:        robot --variable PLATFORM:local Tests/unified/ios/UnifiedTestiOS.robot
...
...              Test Phases (based on base_test_ios.py):
...              - Phase 1: Find app title element (5x) and get buttons
...              - Phase 2: Click app title and navigate to HTTP
...              - Phase 3: Enter URL in navigation bar
...              - Phase 4: Pinch gesture and navigate home
...              - Phase 5: Get element properties (text, contexts, screenshot)
...              - Phase 6: Touch actions (tap, long press)
...              - Phase 7: Window rect and swipe gesture
...              - Phase 8: Navigate to HTTP, enter URL, click Go
...              - Phase 9: Switch to webview context
...              - Phase 10: App lifecycle (terminate/activate) for multi-iteration

# CRITICAL: Import trace interceptor FIRST to capture all command timing
Library     ../../../detailed_trace.py
Library     AppiumLibrary
Library     Collections
Library     String
Resource    ../common/UnifiedKeywords.robot
Resource    ../common/UnifiedVariables.robot

Test Setup       Open Unified App With Trace
Test Teardown    Close Unified App With Trace

*** Test Cases ***
iOS Base Test Single Iteration
    [Documentation]    Executes complete iOS test suite - single iteration
    ...                Based on base_test_ios.py run_new_baseios_test()
    [Tags]    ios    smoke    unified    single

    Log    ========================================    console=yes
    Log    UNIFIED iOS TEST SUITE    console=yes
    Log    Platform: ${PLATFORM}    console=yes
    Log    Device: ${DEVICE_NAME} (iOS ${PLATFORM_VERSION})    console=yes
    Log    App: AWS Device Farm Sample App    console=yes
    Log    ========================================    console=yes

    Run Complete iOS Test Suite    iterations=1

iOS Base Test Multiple Iterations
    [Documentation]    Executes complete iOS test suite with app restart - 3 iterations
    ...                Based on base_test_ios.py run_new_baseios_test(no_of_itr_base_script=3)
    [Tags]    ios    regression    unified    multiple

    Log    ========================================    console=yes
    Log    UNIFIED iOS TEST SUITE (3 iterations)    console=yes
    Log    Platform: ${PLATFORM}    console=yes
    Log    Device: ${DEVICE_NAME} (iOS ${PLATFORM_VERSION})    console=yes
    Log    App: AWS Device Farm Sample App    console=yes
    Log    ========================================    console=yes

    Run Complete iOS Test Suite    iterations=3

*** Keywords ***
Open Unified App With Trace
    [Documentation]    Opens app and initializes trace
    Reset Trace
    Open Unified App

Close Unified App With Trace
    [Documentation]    Closes app and prints trace summary
    Close Unified App
    # Print detailed trace from Python interceptor
    ${count}=    Get Total Commands
    ${http_time}=    Get Total Http Time
    ${gap_time}=    Get Total Gap Time
    Log    \n========== HTTP TRACE SUMMARY ==========    console=yes
    Log    Total Commands: ${count}    console=yes
    Log    Total HTTP Time (${PLATFORM}): ${http_time}ms    console=yes
    Log    Total Gap Time (Robot/Client): ${gap_time}ms    console=yes
    Print Trace Summary
    Write Trace To File    platform=${PLATFORM}
    Write Trace To Csv    platform=${PLATFORM}
