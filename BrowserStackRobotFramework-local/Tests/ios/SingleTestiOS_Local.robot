*** Settings ***
Documentation    Local iOS App Test Suite
...              Runs on real iOS device connected via USB
...
...              Prerequisites:
...              1. Appium server running on localhost:4723
...              2. WebDriverAgent running on device (port 8100)
...              3. iOS device connected via USB
...
...              Test Phases:
...              - Phase 1: App Launch & State Detection
...              - Phase 2: Settings Configuration (Dev environment)
...              - Phase 3: Login Flow
...              - Phase 4: Dashboard State Detection
...              - Phase 5: Test 1 - Group Search Filter
...              - Phase 6: Navigate back to Dashboard
...              - Phase 7: Test 2 - Select All
...
...              Usage: robot --outputdir ./results ./Tests/ios/SingleTestiOS_Local.robot

# CRITICAL: Import trace interceptor FIRST to capture all command timing
Library     ../../detailed_trace.py
Library     AppiumLibrary
Library     Collections
Library     String
Resource    ../common/LocalKeywordsFile.robot
Resource    ../common/LocalVariables.robot

Test Setup       Open App With Trace
Test Teardown    Close App With Trace

*** Test Cases ***
Complete iOS App Test Suite - Local Device
    [Documentation]    Executes complete test suite on local iOS device
    [Tags]    ios    local    smoke    regression

    Log    Local iOS Test - Robot Framework    console=yes
    Log    Device: iPhone 14 Pro (00008110-001514300A46401E)    console=yes
    Log    Appium: http://127.0.0.1:4723    console=yes

    Run Complete Test Suite

*** Keywords ***
Open App With Trace
    Reset Trace
    Open App

Close App With Trace
    Close App
    # Print detailed trace
    ${count}=    Get Total Commands
    ${http_time}=    Get Total Http Time
    ${gap_time}=    Get Total Gap Time
    Log    \n========== TRACE SUMMARY ==========    console=yes
    Log    Total Commands: ${count}    console=yes
    Log    Total HTTP Time (Appium): ${http_time}ms    console=yes
    Log    Total Gap Time (Robot/Client): ${gap_time}ms    console=yes
    Print Trace Summary
    Write Trace To File    local_detailed_trace.txt
    Write Trace To Csv    local_detailed_trace.csv
