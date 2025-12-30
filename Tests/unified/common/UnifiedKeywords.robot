*** Settings ***
Library    AppiumLibrary
Library    Collections
Library    String
Library    DateTime
Resource   UnifiedVariables.robot

*** Variables ***
# Timing storage - will be populated during test execution
@{TIMING_LOG}    # List to store all timing entries
${TEST_START_TIME}    ${EMPTY}

*** Keywords ***
# ==============================================================================
# TIMING HELPER KEYWORDS
# ==============================================================================

Initialize Timing
    [Documentation]    Initialize the timing system at the start of test
    ${start}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S.%f
    Set Suite Variable    ${TEST_START_TIME}    ${start}
    Set Suite Variable    @{TIMING_LOG}    @{EMPTY}
    Log    ========================================    console=yes
    Log    TIMING INITIALIZED AT: ${start}    console=yes
    Log    Platform: ${PLATFORM}    console=yes
    Log    ========================================    console=yes

Get Timestamp
    [Documentation]    Returns current timestamp in readable format
    ${ts}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S.%f
    RETURN    ${ts}

Get Elapsed Ms
    [Documentation]    Returns elapsed milliseconds from a start timestamp
    [Arguments]    ${start_ts}
    ${end_ts}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S.%f
    ${elapsed}=    Subtract Date From Date    ${end_ts}    ${start_ts}    result_format=number
    ${elapsed_ms}=    Evaluate    round(${elapsed} * 1000, 2)
    RETURN    ${elapsed_ms}

Log Step Start
    [Documentation]    Logs the start of a step with timestamp
    [Arguments]    ${step_name}
    ${ts}=    Get Timestamp
    Log    TIMING START: ${step_name} at ${ts}    console=yes
    RETURN    ${ts}

Log Step End
    [Documentation]    Logs the end of a step with duration
    [Arguments]    ${step_name}    ${start_ts}
    ${elapsed_ms}=    Get Elapsed Ms    ${start_ts}
    ${end_ts}=    Get Timestamp
    Log    TIMING END: ${step_name} at ${end_ts} (Duration: ${elapsed_ms}ms)    console=yes
    ${entry}=    Create Dictionary    step=${step_name}    start=${start_ts}    end=${end_ts}    duration_ms=${elapsed_ms}
    Append To List    ${TIMING_LOG}    ${entry}
    RETURN    ${elapsed_ms}

Log Substep
    [Documentation]    Logs a substep with timestamp
    [Arguments]    ${substep_name}    ${parent_start_ts}
    ${ts}=    Get Timestamp
    ${elapsed_ms}=    Get Elapsed Ms    ${parent_start_ts}
    Log    TIMING SUBSTEP: ${substep_name} at ${ts} (+${elapsed_ms}ms from phase start)    console=yes
    RETURN    ${ts}

Print Timing Summary
    [Documentation]    Prints a detailed timing summary at the end of the test
    Log    ================================================================================    console=yes
    Log    DETAILED TIMING SUMMARY    console=yes
    Log    ================================================================================    console=yes
    ${end_ts}=    Get Timestamp
    ${total_elapsed}=    Get Elapsed Ms    ${TEST_START_TIME}
    Log    Platform: ${PLATFORM}    console=yes
    Log    Test Start: ${TEST_START_TIME}    console=yes
    Log    Test End: ${end_ts}    console=yes
    Log    Total Duration: ${total_elapsed}ms (${total_elapsed / 1000}s)    console=yes
    Log    --------------------------------------------------------------------------------    console=yes
    Log    STEP-BY-STEP BREAKDOWN:    console=yes
    Log    --------------------------------------------------------------------------------    console=yes

    ${step_num}=    Set Variable    1
    FOR    ${entry}    IN    @{TIMING_LOG}
        ${step}=    Get From Dictionary    ${entry}    step
        ${duration}=    Get From Dictionary    ${entry}    duration_ms
        ${start}=    Get From Dictionary    ${entry}    start
        ${end}=    Get From Dictionary    ${entry}    end
        ${pct}=    Evaluate    round((${duration} / ${total_elapsed}) * 100, 2) if ${total_elapsed} > 0 else 0
        Log    ${step_num}. ${step}    console=yes
        Log    - Start: ${start}    console=yes
        Log    - End: ${end}    console=yes
        Log    - Duration: ${duration}ms (${pct}% of total)    console=yes
        Log    --------------------------------------------------------------------------------    console=yes
        ${step_num}=    Evaluate    ${step_num} + 1
    END

    Log    ================================================================================    console=yes
    Log    END OF TIMING SUMMARY    console=yes
    Log    ================================================================================    console=yes

# ==============================================================================
# PLATFORM-SPECIFIC SETUP AND TEARDOWN
# ==============================================================================

Open Unified App
    [Documentation]    Opens iOS app based on selected platform (browserstack, lambdatest, local)
    Initialize Timing
    ${phase_start}=    Log Step Start    SETUP: Open iOS App on ${PLATFORM}

    IF    '${PLATFORM}' == 'browserstack'
        Open App On BrowserStack
    ELSE IF    '${PLATFORM}' == 'lambdatest'
        Open App On LambdaTest
    ELSE IF    '${PLATFORM}' == 'local'
        Open App On Local
    ELSE
        Fail    Unknown platform: ${PLATFORM}. Use browserstack, lambdatest, or local
    END

    # Disable automatic screenshot capture on failure
    # Register Keyword To Run On Failure    NONE
    Set Appium Timeout    ${IMPLICIT_WAIT}
    Log Step End    SETUP: Open iOS App on ${PLATFORM}    ${phase_start}

Close Unified App
    [Documentation]    Closes the app and ends the session
    ${phase_start}=    Log Step Start    TEARDOWN: Close App
    Run Keyword And Ignore Error    Close Application
    Log Step End    TEARDOWN: Close App    ${phase_start}
    Print Timing Summary

# ==============================================================================
# BROWSERSTACK SPECIFIC SETUP (iOS)
# ==============================================================================

Open App On BrowserStack
    [Documentation]    Opens iOS app on BrowserStack
    Log    Opening iOS app on BrowserStack...    console=yes

    ${bstack_options}=    Create Dictionary
    ...    userName=${BSTACK_USERNAME}
    ...    accessKey=${BSTACK_ACCESS_KEY}
    ...    projectName=Unified iOS Robot Framework
    ...    buildName=iOS Unified Test Suite
    ...    sessionName=Robot Framework iOS Unified Test
    ...    appiumVersion=${BSTACK_APPIUM_VERSION}
    ...    debug=${FALSE}
    ...    networkLogs=${FALSE}
    ...    deviceLogs=${FALSE}
    ...    accessibility=${FALSE}
    ...    interactiveDebugging=${FALSE}
    ...    video=${TRUE}
    ...    deviceName=${DEVICE_NAME}
    ...    osVersion=${PLATFORM_VERSION}

    Open Application    ${BSTACK_REMOTE_URL}
    ...    platformName=${PLATFORM_NAME}
    ...    appium:app=${BSTACK_APP_URL}
    ...    appium:bundleId=${BUNDLE_ID}
    ...    appium:automationName=${AUTOMATION_NAME}
    ...    appium:autoAcceptAlerts=${TRUE}
    ...    appium:newCommandTimeout=300
    ...    bstack:options=${bstack_options}

    Log    BrowserStack iOS app opened successfully    console=yes

# ==============================================================================
# LAMBDATEST SPECIFIC SETUP (iOS)
# ==============================================================================

Open App On LambdaTest
    [Documentation]    Opens iOS app on LambdaTest
    Log    Opening iOS app on LambdaTest...    console=yes

    ${lt_options}=    Create Dictionary
    ...    w3c=${TRUE}
    ...    platformName=${PLATFORM_NAME}
    ...    deviceName=${DEVICE_NAME}
    ...    platformVersion=${PLATFORM_VERSION}
    ...    app=${LT_APP_URL}
    ...    isRealMobile=${TRUE}
    ...    build=iOS Unified Robot Framework Build
    ...    name=iOS Unified Test Session
    ...    project=Robot Framework iOS Unified
    ...    devicelog=${FALSE}
    ...    network=${FALSE}
    ...    df:liveVideo=${FALSE}
    ...    accessibility=${FALSE}
    ...    debug=${FALSE}
    ...    video=${TRUE}
    ...    visual=${TRUE}
    ...    console=${TRUE}

    Open Application    ${LT_REMOTE_URL}
    ...    platformName=${PLATFORM_NAME}
    ...    appium:deviceName=${DEVICE_NAME}
    ...    appium:platformVersion=${PLATFORM_VERSION}
    ...    appium:app=${LT_APP_URL}
    ...    appium:automationName=${AUTOMATION_NAME}
    ...    appium:autoAcceptAlerts=${TRUE}
    ...    appium:newCommandTimeout=300
    ...    lt:options=${lt_options}

    Log    LambdaTest iOS app opened successfully    console=yes

# ==============================================================================
# LOCAL SPECIFIC SETUP (iOS)
# ==============================================================================

Open App On Local
    [Documentation]    Opens iOS app on local device via Appium
    Log    Opening iOS app on local device...    console=yes

    Open Application    ${LOCAL_REMOTE_URL}
    ...    platformName=${PLATFORM_NAME}
    ...    appium:deviceName=${DEVICE_NAME}
    ...    appium:platformVersion=${PLATFORM_VERSION}
    ...    appium:automationName=${AUTOMATION_NAME}
    ...    appium:udid=${LOCAL_DEVICE_UDID}
    ...    appium:bundleId=${BUNDLE_ID}
    ...    appium:autoAcceptAlerts=${TRUE}
    ...    appium:wdaLocalPort=${LOCAL_WDA_PORT}
    ...    appium:waitForQuiescence=${WAIT_FOR_QUIESCENCE}

    Log    Local iOS app opened successfully    console=yes

# ==============================================================================
# SAFE HELPER KEYWORDS (Platform agnostic)
# ==============================================================================

Get Element Count Safe
    [Documentation]    Safely gets element count, returns 0 on failure
    [Arguments]    ${locator}
    ${status}    ${elements}=    Run Keyword And Ignore Error    Get WebElements    ${locator}
    IF    '${status}' == 'PASS'
        ${count}=    Get Length    ${elements}
        RETURN    ${count}
    ELSE
        RETURN    0
    END

Check Element Displayed Safe
    [Documentation]    Safely checks if element is displayed
    [Arguments]    ${locator}
    ${status}=    Run Keyword And Return Status    Element Should Be Visible    ${locator}
    RETURN    ${status}

Check Element Enabled Safe
    [Documentation]    Safely checks if element is enabled
    [Arguments]    ${locator}
    ${status}    ${result}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    enabled
    IF    '${status}' == 'PASS'
        RETURN    ${result}
    ELSE
        RETURN    false
    END

Get Element Text Safe
    [Documentation]    Safely gets element text, returns empty string on failure
    [Arguments]    ${locator}
    ${status}    ${text}=    Run Keyword And Ignore Error    Get Text    ${locator}
    IF    '${status}' == 'PASS'
        RETURN    ${text}
    ELSE
        RETURN    ${EMPTY}
    END

Get Element Attribute Safe
    [Documentation]    Safely gets element attribute, returns empty string on failure
    [Arguments]    ${locator}    ${attribute}
    ${status}    ${value}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    ${attribute}
    IF    '${status}' == 'PASS'
        RETURN    ${value}
    ELSE
        RETURN    ${EMPTY}
    END

Click Element Safe
    [Documentation]    Safely clicks element, logs error on failure
    [Arguments]    ${locator}
    ${status}=    Run Keyword And Return Status    Click Element    ${locator}
    IF    not ${status}
        Log    Click failed for ${locator}    console=yes
    END
    RETURN    ${status}

Input Text Safe
    [Documentation]    Safely inputs text to element
    [Arguments]    ${locator}    ${text}
    ${status}=    Run Keyword And Return Status    Input Text    ${locator}    ${text}
    IF    not ${status}
        Log    Input text failed for ${locator}    console=yes
    END
    RETURN    ${status}

Clear Element Safe
    [Documentation]    Safely clears element text
    [Arguments]    ${locator}
    ${status}=    Run Keyword And Return Status    Clear Text    ${locator}
    IF    not ${status}
        Log    Clear text failed for ${locator}    console=yes
    END
    RETURN    ${status}

Get WebElements Safe
    [Documentation]    Safely gets web elements, returns empty list on failure
    [Arguments]    ${locator}
    ${status}    ${elements}=    Run Keyword And Ignore Error    Get WebElements    ${locator}
    IF    '${status}' == 'PASS'
        RETURN    ${elements}
    ELSE
        RETURN    @{EMPTY}
    END

Get App Contexts
    [Documentation]    Gets available contexts (renamed to avoid conflict)
    ${status}    ${contexts}=    Run Keyword And Ignore Error    AppiumLibrary.Get Contexts
    IF    '${status}' == 'PASS'
        RETURN    ${contexts}
    ELSE
        RETURN    @{EMPTY}
    END

Switch To Context Safe
    [Documentation]    Safely switches to specified context
    [Arguments]    ${context}
    ${status}=    Run Keyword And Return Status    Switch Application    ${context}
    IF    not ${status}
        Log    Failed to switch to context: ${context}    console=yes
    END
    RETURN    ${status}

Execute Pinch Gesture
    [Documentation]    Executes pinch gesture
    [Arguments]    ${scale}=${PINCH_SCALE}    ${velocity}=${PINCH_VELOCITY}
    &{params}=    Create Dictionary    scale=${scale}    velocity=${velocity}
    ${status}=    Run Keyword And Return Status    Execute Script    mobile: pinch    &{params}
    Log    Pinch gesture result: ${status}    console=yes
    RETURN    ${status}

Execute Swipe Gesture
    [Documentation]    Executes swipe gesture
    [Arguments]    ${direction}=down
    &{params}=    Create Dictionary    direction=${direction}
    ${status}=    Run Keyword And Return Status    Execute Script    mobile: swipe    &{params}
    Log    Swipe ${direction} result: ${status}    console=yes
    RETURN    ${status}

Tap At Coordinates
    [Documentation]    Taps at specified coordinates
    [Arguments]    ${x}    ${y}
    &{params}=    Create Dictionary    x=${x}    y=${y}
    ${status}=    Run Keyword And Return Status    Execute Script    mobile: tap    &{params}
    IF    not ${status}
        # Fallback: Try Click A Point
        ${status}=    Run Keyword And Return Status    Click A Point    ${x}    ${y}
    END
    Log    Tap at (${x}, ${y}) result: ${status}    console=yes
    RETURN    ${status}

Long Press At Coordinates
    [Documentation]    Long press at specified coordinates
    [Arguments]    ${x}    ${y}    ${duration}=${LONG_PRESS_DURATION}
    ${duration_sec}=    Evaluate    ${duration} / 1000.0
    &{params}=    Create Dictionary    x=${x}    y=${y}    duration=${duration_sec}
    ${status}=    Run Keyword And Return Status    Execute Script    mobile: touchAndHold    &{params}
    Log    Long press at (${x}, ${y}) result: ${status}    console=yes
    RETURN    ${status}

Get Element Rect Safe
    [Documentation]    Gets element rect (location + size)
    [Arguments]    ${locator}
    ${location}=    Run Keyword And Ignore Error    Get Element Location    ${locator}
    ${size}=    Run Keyword And Ignore Error    Get Element Size    ${locator}
    IF    '${location}[0]' == 'PASS' and '${size}[0]' == 'PASS'
        ${rect}=    Create Dictionary
        ...    x=${location}[1][x]
        ...    y=${location}[1][y]
        ...    width=${size}[1][width]
        ...    height=${size}[1][height]
        RETURN    ${rect}
    ELSE
        RETURN    ${EMPTY}
    END

Perform Touch Action On Element
    [Documentation]    Performs touch action (press and release) on element
    [Arguments]    ${locator}
    ${location}=    Get Element Location    ${locator}
    ${size}=    Get Element Size    ${locator}
    ${x}=    Evaluate    int(${location}[x] + ${size}[width] / 2)
    ${y}=    Evaluate    int(${location}[y] + ${size}[height] / 2)
    Tap At Coordinates    ${x}    ${y}

Terminate App Safe
    [Documentation]    Safely terminates the app
    &{params}=    Create Dictionary    bundleId=${BUNDLE_ID}
    ${status}=    Run Keyword And Return Status    Execute Script    mobile: terminateApp    &{params}
    Log    Terminate app result: ${status}    console=yes
    RETURN    ${status}

Activate App Safe
    [Documentation]    Safely activates the app
    &{params}=    Create Dictionary    bundleId=${BUNDLE_ID}
    ${status}=    Run Keyword And Return Status    Execute Script    mobile: activateApp    &{params}
    Log    Activate app result: ${status}    console=yes
    RETURN    ${status}

# ==============================================================================
# iOS BASE TEST PHASES (Based on base_test_ios.py)
# ==============================================================================

Run iOS Base Test
    [Documentation]    Runs iOS base test - equivalent to base_test_ios.py
    [Arguments]    ${iterations}=1

    Log    Starting iOS base test with ${iterations} iteration(s)    console=yes
    Log    Platform: ${PLATFORM}    console=yes

    FOR    ${i}    IN RANGE    ${iterations}
        Log    ========== ITERATION ${i + 1}/${iterations} ==========    console=yes

        # Phase 1: Find app title element and buttons
        iOS Phase 1 Find Elements

        # Phase 2: Click app title and navigate to HTTP
        iOS Phase 2 Navigate To HTTP

        # Phase 3: Enter URL in navigation bar and get page source
        iOS Phase 3 Enter URL

        # Phase 4: Pinch gesture and navigate home
        iOS Phase 4 Pinch And Home

        # Phase 5: Get element text, contexts, screenshot
        iOS Phase 5 Element Properties

        # Phase 6: Touch actions
        iOS Phase 6 Touch Actions

        # Phase 7: Get window rect and swipe
        iOS Phase 7 Window And Swipe

        # Phase 8: Navigate to HTTP again, enter URL, click Go
        iOS Phase 8 HTTP And Go

        # Phase 9: Switch to webview context
        iOS Phase 9 Webview Context

        IF    ${i} < ${iterations} - 1
            # App lifecycle for multi-iteration
            iOS Phase 10 App Lifecycle
        END
    END

    Log    ========== ALL ${iterations} ITERATIONS COMPLETE ==========    console=yes

iOS Phase 1 Find Elements
    [Documentation]    Phase 1: Find app title element multiple times and get buttons
    ${phase_start}=    Log Step Start    Phase 1: Find Elements

    # Find app title element
    ${element}=    Get WebElement    ${LOC_APP_TITLE}
    Log    Found app title element    console=yes

    # Find element 5 times and check is_displayed, is_enabled
    FOR    ${x}    IN RANGE    5
        ${find_start}=    Get Timestamp
        ${element}=    Get WebElement    ${LOC_APP_TITLE}
        ${find_elapsed}=    Get Elapsed Ms    ${find_start}
        Log    Find #${x + 1}: ${find_elapsed}ms    console=yes

        ${is_displayed}=    Check Element Displayed Safe    ${LOC_APP_TITLE}
        ${is_enabled}=    Check Element Enabled Safe    ${LOC_APP_TITLE}
        Log    Displayed: ${is_displayed}, Enabled: ${is_enabled}    console=yes

        ${buttons}=    Get WebElements Safe    ${LOC_ALL_BUTTONS}
        ${button_count}=    Get Length    ${buttons}
        Log    Found ${button_count} buttons    console=yes
    END

    Log Step End    Phase 1: Find Elements    ${phase_start}

iOS Phase 2 Navigate To HTTP
    [Documentation]    Phase 2: Click app title and navigate to HTTP
    ${phase_start}=    Log Step Start    Phase 2: Navigate to HTTP

    # Click app title element
    Click Element Safe    ${LOC_APP_TITLE}
    Sleep    1s

    # Find and click HTTP button
    ${http_status}=    Click Element Safe    ${LOC_HTTP_BUTTON}
    Log    HTTP button click: ${http_status}    console=yes
    Sleep    1s

    Log Step End    Phase 2: Navigate to HTTP    ${phase_start}

iOS Phase 3 Enter URL
    [Documentation]    Phase 3: Enter URL in navigation bar and get page source
    ${phase_start}=    Log Step Start    Phase 3: Enter URL

    # Find navigation bar and enter URL
    ${nav_bar_count}=    Get Element Count Safe    ${LOC_NAVIGATION_BAR}
    Log    Navigation bar count: ${nav_bar_count}    console=yes

    IF    ${nav_bar_count} > 0
        Input Text Safe    ${LOC_NAVIGATION_BAR}    ${TEST_URL}
        Log    Entered URL: ${TEST_URL}    console=yes
    END

    # Get page source
    ${page_source}=    Run Keyword And Ignore Error    Get Source
    IF    '${page_source}[0]' == 'PASS'
        ${source_length}=    Get Length    ${page_source}[1]
        Log    Page source length: ${source_length} chars    console=yes
    END

    Log Step End    Phase 3: Enter URL    ${phase_start}

iOS Phase 4 Pinch And Home
    [Documentation]    Phase 4: Pinch gesture and navigate home
    ${phase_start}=    Log Step Start    Phase 4: Pinch and Home

    # Execute pinch gesture
    Execute Pinch Gesture    scale=${PINCH_SCALE}    velocity=${PINCH_VELOCITY}

    # Find and click Home button
    ${home_status}=    Click Element Safe    ${LOC_HOME_BUTTON}
    Log    Home button click: ${home_status}    console=yes
    Sleep    1s

    Log Step End    Phase 4: Pinch and Home    ${phase_start}

iOS Phase 5 Element Properties
    [Documentation]    Phase 5: Get element text, contexts, screenshot, clear, attribute
    ${phase_start}=    Log Step Start    Phase 5: Element Properties

    # Find app title again
    ${element_count}=    Get Element Count Safe    ${LOC_APP_TITLE}
    Log    App title element count: ${element_count}    console=yes

    # Get element text
    ${element_text}=    Get Element Text Safe    ${LOC_APP_TITLE}
    Log    Element text: ${element_text}    console=yes

    # Get contexts
    ${contexts}=    Get App Contexts
    Log    Contexts: ${contexts}    console=yes

    # Take screenshot
    ${screenshot_status}=    Run Keyword And Return Status    Capture Page Screenshot
    Log    Screenshot captured: ${screenshot_status}    console=yes

    # Clear element (may not work on static text)
    ${clear_status}=    Clear Element Safe    ${LOC_APP_TITLE}
    Log    Clear element result: ${clear_status}    console=yes

    # Get attribute 'name'
    ${attribute_value}=    Get Element Attribute Safe    ${LOC_APP_TITLE}    name
    Log    Attribute 'name': ${attribute_value}    console=yes

    Log Step End    Phase 5: Element Properties    ${phase_start}

iOS Phase 6 Touch Actions
    [Documentation]    Phase 6: Touch actions - tap on element and at coordinates
    ${phase_start}=    Log Step Start    Phase 6: Touch Actions

    # Touch action on element (move to, pointer down, release)
    Perform Touch Action On Element    ${LOC_APP_TITLE}

    # Get element rect
    ${element_rect}=    Get Element Rect Safe    ${LOC_APP_TITLE}
    Log    Element rect: ${element_rect}    console=yes

    # Long press at coordinates (100, 200) for 300ms
    Long Press At Coordinates    100    200    ${LONG_PRESS_DURATION}

    Log Step End    Phase 6: Touch Actions    ${phase_start}

iOS Phase 7 Window And Swipe
    [Documentation]    Phase 7: Get window rect and perform swipe/tap
    ${phase_start}=    Log Step Start    Phase 7: Window and Swipe

    # Get window dimensions
    ${width}=    Get Window Width
    ${height}=    Get Window Height
    Log    Window dimensions: ${width}x${height}    console=yes

    # Execute swipe down
    Execute Swipe Gesture    direction=down

    # Tap at coordinates (100, 200)
    Tap At Coordinates    100    200

    Log Step End    Phase 7: Window and Swipe    ${phase_start}

iOS Phase 8 HTTP And Go
    [Documentation]    Phase 8: Navigate to HTTP again, enter URL, click Go
    ${phase_start}=    Log Step Start    Phase 8: HTTP and Go

    # Click HTTP button
    ${http_status}=    Click Element Safe    ${LOC_HTTP_BUTTON}
    Log    HTTP button click: ${http_status}    console=yes
    Sleep    1s

    # Enter URL in navigation bar
    ${nav_bar_count}=    Get Element Count Safe    ${LOC_NAVIGATION_BAR}
    IF    ${nav_bar_count} > 0
        Input Text Safe    ${LOC_NAVIGATION_BAR}    ${TEST_URL}
        Log    Entered URL: ${TEST_URL}    console=yes
    END

    # Click Go button
    ${go_status}=    Click Element Safe    ${LOC_GO_BUTTON}
    Log    Go button click: ${go_status}    console=yes
    Sleep    2s

    Log Step End    Phase 8: HTTP and Go    ${phase_start}

iOS Phase 9 Webview Context
    [Documentation]    Phase 9: Switch to webview context and get page source
    ${phase_start}=    Log Step Start    Phase 9: Webview Context

    # Get contexts
    ${contexts}=    Get App Contexts
    Log    Available contexts: ${contexts}    console=yes

    ${context_count}=    Get Length    ${contexts}
    IF    ${context_count} > 1
        # Switch to webview (second context)
        ${webview}=    Get From List    ${contexts}    1
        Log    Switching to webview: ${webview}    console=yes

        # Try to switch context using Execute Script
        &{context_params}=    Create Dictionary    name=${webview}
        ${switch_status}=    Run Keyword And Return Status    Execute Script    mobile: context    &{context_params}

        IF    not ${switch_status}
            Log    Could not switch to webview context    console=yes
        ELSE
            # Get page source in webview
            ${page_source}=    Run Keyword And Ignore Error    Get Source
            IF    '${page_source}[0]' == 'PASS'
                ${source_length}=    Get Length    ${page_source}[1]
                Log    Webview page source length: ${source_length} chars    console=yes
            END
        END
    ELSE
        Log    No webview context available    console=yes
    END

    Log Step End    Phase 9: Webview Context    ${phase_start}

iOS Phase 10 App Lifecycle
    [Documentation]    Phase 10: Terminate and reactivate app (for multi-iteration)
    ${phase_start}=    Log Step Start    Phase 10: App Lifecycle

    # Switch back to native context first
    &{native_params}=    Create Dictionary    name=NATIVE_APP
    Run Keyword And Ignore Error    Execute Script    mobile: context    &{native_params}

    # Terminate app
    Terminate App Safe
    Sleep    2s

    # Activate app
    Activate App Safe
    Sleep    3s

    Log Step End    Phase 10: App Lifecycle    ${phase_start}

# ==============================================================================
# MAIN TEST KEYWORD
# ==============================================================================

Run Complete iOS Test Suite
    [Documentation]    Runs the complete iOS test suite based on base_test_ios.py
    [Arguments]    ${iterations}=1
    ${suite_start}=    Get Timestamp

    Run iOS Base Test    iterations=${iterations}

    ${suite_elapsed}=    Get Elapsed Ms    ${suite_start}
    Log    ========================================    console=yes
    Log    iOS TEST SUITE COMPLETE    console=yes
    Log    Platform: ${PLATFORM}    console=yes
    Log    Iterations: ${iterations}    console=yes
    Log    Total Execution Time: ${suite_elapsed}ms    console=yes
    Log    ========================================    console=yes
