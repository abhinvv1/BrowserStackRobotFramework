*** Settings ***
Documentation    LambdaTest Android App Automate Test Suite
...              Based on basetest.py script for com.mnt.espressotesting app
...
...              Test Operations:
...              - Permission handling
...              - Element finding and interactions
...              - Text input and clearing
...              - Device info and contexts
...              - Screenshots
...              - Touch actions and long press
...              - App lifecycle (terminate/activate)
...
...              Usage: robot --outputdir ./results ./Tests/lambdatest/android/AndroidTest.robot
...              Parallel: pabot --processes 2 --outputdir ./results ./Tests/lambdatest/android/

# CRITICAL: Import trace interceptor FIRST to capture all command timing
Library     ../../../detailed_trace.py
Library     AppiumLibrary
Library     Collections
Library     String
Resource    ../common/LTKeywordsFile.robot
Resource    ../common/LTVariables.robot

Test Setup       Open LT App With Trace
Test Teardown    Close LT App With Trace

*** Test Cases ***
LT Android Base Test Single Iteration
    [Documentation]    Executes complete Android test suite - single iteration
    [Tags]    android    smoke    lambdatest    single

    Log    LambdaTest Android Session - Robot Framework    console=yes
    Log    App: ${APP_PACKAGE}    console=yes
    Log    Device: ${DEVICE_NAME} (Android ${PLATFORM_VERSION})    console=yes

    Run LT Android Test Suite    iterations=1

LT Android Base Test Multiple Iterations
    [Documentation]    Executes complete Android test suite with app restart - 3 iterations
    [Tags]    android    regression    lambdatest    multiple

    Log    LambdaTest Android Session - Robot Framework (3 iterations)    console=yes
    Log    App: ${APP_PACKAGE}    console=yes
    Log    Device: ${DEVICE_NAME} (Android ${PLATFORM_VERSION})    console=yes

    Run LT Android Test Suite    iterations=3

*** Keywords ***
Open LT App With Trace
    Reset Trace
    Open LT App

Close LT App With Trace
    Close LT App
    # Print detailed trace
    ${count}=    Get Total Commands
    ${http_time}=    Get Total Http Time
    ${gap_time}=    Get Total Gap Time
    Log    \n========== TRACE SUMMARY ==========    console=yes
    Log    Total Commands: ${count}    console=yes
    Log    Total HTTP Time (LambdaTest): ${http_time}ms    console=yes
    Log    Total Gap Time (Robot/Client): ${gap_time}ms    console=yes
    Print Trace Summary
    Write Trace To File
    Write Trace To Csv
