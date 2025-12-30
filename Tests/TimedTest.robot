*** Settings ***
# CRITICAL: Import HttpInterceptor FIRST - it patches urllib3 before Appium uses it
Library    ../http_interceptor.py
Library    AppiumLibrary
Library    Collections
Library    String
Library    DateTime
Resource   common/Variables.robot
Resource   common/KeywordsFile.robot

*** Test Cases ***
Run Full Test With HTTP Timing Analysis
    [Documentation]    Runs the complete test with HTTP-level timing analysis
    ...                This captures ACTUAL network time for every Appium command
    [Tags]    timing    full

    # The interceptor auto-installs, but we can reset timing data
    Reset Http Timing

    # Run the full test suite
    Open App
    Run Complete Test Suite
    Close App

    # Print comprehensive HTTP timing report
    Print Http Timing Report

Minimal Timing Test
    [Documentation]    Quick test to verify timing capture is working
    [Tags]    timing    minimal

    Reset Http Timing

    # Just do app setup
    Open App

    # Check timing so far
    ${count}=    Get Http Request Count
    ${time}=    Get Total Http Time
    Log    After Open App: ${count} requests, ${time}ms total    console=yes

    # Close and report
    Close App

    # Check after close
    ${count2}=    Get Http Request Count
    ${time2}=    Get Total Http Time
    Log    After Close App: ${count2} requests, ${time2}ms total    console=yes

    Print Http Timing Report
