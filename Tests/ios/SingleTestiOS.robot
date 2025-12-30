*** Settings ***
Documentation    Complete iOS App Automate Test Suite
...              Replays BrowserStack session 62045dc46446ec17a64542ac752b20833fcf85d3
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
...              Usage: robot --outputdir ./results ./Tests/ios/SingleTestiOS.robot

# CRITICAL: Import trace interceptor FIRST to capture all command timing
Library     ../../detailed_trace.py
Library     AppiumLibrary
Library     Collections
Library     String
Resource    ../common/KeywordsFile.robot
Resource    ../common/Variables.robot

Test Setup       Open App With Trace
Test Teardown    Close App With Trace

*** Test Cases ***
Complete iOS App Test Suite
    [Documentation]    Executes complete test suite covering all phases
    [Tags]    ios    smoke    regression    browserstack

    Log    BrowserStack Session Replay - Robot Framework    console=yes
    Log    Session: 62045dc46446ec17a64542ac752b20833fcf85d3    console=yes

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
    Log    Total HTTP Time (BrowserStack): ${http_time}ms    console=yes
    Log    Total Gap Time (Robot/Client): ${gap_time}ms    console=yes
    Print Trace Summary
    Write Trace To File
    Write Trace To Csv
