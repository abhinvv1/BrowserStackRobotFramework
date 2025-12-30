*** Settings ***
Library    AppiumLibrary
Library    Collections
Library    String
Library    DateTime
Resource   LTVariables.robot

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
    # Add to timing log
    ${entry}=    Create Dictionary    step=${step_name}    start=${start_ts}    end=${end_ts}    duration_ms=${elapsed_ms}
    Append To List    ${TIMING_LOG}    ${entry}
    RETURN    ${elapsed_ms}

Log Substep
    [Documentation]    Logs a substep with timestamp and returns elapsed time from parent start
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

    # Sort and show top time consumers
    Log    TOP TIME CONSUMERS (sorted by duration):    console=yes
    Log    --------------------------------------------------------------------------------    console=yes
    ${sorted_entries}=    Sort Timing Entries    ${TIMING_LOG}
    ${rank}=    Set Variable    1
    FOR    ${entry}    IN    @{sorted_entries}
        ${step}=    Get From Dictionary    ${entry}    step
        ${duration}=    Get From Dictionary    ${entry}    duration_ms
        ${pct}=    Evaluate    round((${duration} / ${total_elapsed}) * 100, 2) if ${total_elapsed} > 0 else 0
        Log    Rank ${rank}: ${step} - ${duration}ms (${pct}%)    console=yes
        ${rank}=    Evaluate    ${rank} + 1
        IF    ${rank} > 10    BREAK
    END

    Log    ================================================================================    console=yes
    Log    END OF TIMING SUMMARY    console=yes
    Log    ================================================================================    console=yes

Sort Timing Entries
    [Documentation]    Sorts timing entries by duration (descending)
    [Arguments]    ${entries}
    ${sorted}=    Evaluate    sorted(${entries}, key=lambda x: x['duration_ms'], reverse=True)
    RETURN    ${sorted}

# ==============================================================================
# SETUP AND TEARDOWN - LAMBDATEST
# ==============================================================================

Open LT App
    [Documentation]    Opens the app on LambdaTest with specified capabilities
    # Initialize timing at the very start
    Initialize Timing
    ${phase_start}=    Log Step Start    SETUP: Open LT App

    ${substep_ts}=    Log Substep    Creating LambdaTest options dictionary    ${phase_start}
    ${lt_options}=    Create Dictionary
    ...    w3c=${TRUE}
    ...    platformName=${PLATFORM_NAME}
    ...    deviceName=${DEVICE_NAME}
    ...    platformVersion=${PLATFORM_VERSION}
    ...    app=${LT_APP_URL}
    ...    isRealMobile=${TRUE}
    ...    build=${BUILD_NAME}
    ...    name=${SESSION_NAME}
    ...    project=${PROJECT_NAME}
    ...    devicelog=${LT_DEVICE_LOG}
    ...    network=${LT_NETWORK_LOG}
    ...    video=${LT_VIDEO}
    ...    visual=${LT_VISUAL}
    ...    console=${LT_CONSOLE}
    ${dict_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] LambdaTest options created in ${dict_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Calling Open Application (LambdaTest connection)    ${phase_start}
    Open Application    ${LT_REMOTE_URL}
    ...    platformName=${PLATFORM_NAME}
    ...    appium:deviceName=${DEVICE_NAME}
    ...    appium:platformVersion=${PLATFORM_VERSION}
    ...    appium:app=${LT_APP_URL}
    ...    appium:automationName=${AUTOMATION_NAME}
    ...    appium:autoGrantPermissions=${TRUE}
    ...    appium:autoAcceptAlerts=${TRUE}
    ...    lt:options=${lt_options}
    ${open_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] *** Open Application (LambdaTest) took ${open_elapsed}ms ***    console=yes

    # CRITICAL: Disable automatic screenshot capture on failure
    Register Keyword To Run On Failure    Nothing
    Log    [TIMING] Disabled automatic screenshot capture    console=yes

    ${substep_ts}=    Log Substep    Setting Appium timeout    ${phase_start}
    Set Appium Timeout    ${IMPLICIT_WAIT}
    ${timeout_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Set Appium Timeout took ${timeout_elapsed}ms    console=yes

    Log Step End    SETUP: Open LT App    ${phase_start}

Close LT App
    [Documentation]    Closes the app and ends the session
    ${phase_start}=    Log Step Start    TEARDOWN: Close LT App
    Run Keyword And Ignore Error    Close Application
    Log Step End    TEARDOWN: Close LT App    ${phase_start}
    # Print the comprehensive timing summary
    Print Timing Summary

# ==============================================================================
# PERMISSION HANDLING
# ==============================================================================

Handle Permission Dialog
    [Documentation]    Handles Android permission dialog using mobile: acceptAlert
    ...                The app shows a location permission dialog that needs to be accepted
    ${phase_start}=    Log Step Start    Handle Permission Dialog

    # Wait for potential permission dialog to appear
    ${substep_ts}=    Log Substep    Waiting for permission dialog    ${phase_start}
    Sleep    3s    Wait for permission dialog to fully load
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Wait for permission dialog took ${step_elapsed}ms    console=yes

    # Try mobile: acceptAlert - this works on LambdaTest for Android permission dialogs
    ${substep_ts}=    Log Substep    Trying mobile: acceptAlert    ${phase_start}
    ${accept_status}=    Run Keyword And Return Status    Execute Script    mobile: acceptAlert
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] mobile: acceptAlert took ${step_elapsed}ms - result: ${accept_status}    console=yes

    # If first attempt failed, try a few more times
    IF    not ${accept_status}
        FOR    ${attempt}    IN RANGE    3
            Log    Retry attempt ${attempt + 1} for acceptAlert    console=yes
            Sleep    1s
            ${retry_status}=    Run Keyword And Return Status    Execute Script    mobile: acceptAlert
            IF    ${retry_status}
                Log    Alert accepted on retry ${attempt + 1}    console=yes
                BREAK
            END
        END
    END

    # Also try clicking specific permission button by resource ID
    ${substep_ts}=    Log Substep    Trying permission button by resource ID    ${phase_start}
    ${perm_btn_locators}=    Create List
    ...    id=com.android.permissioncontroller:id/permission_allow_foreground_only_button
    ...    id=com.android.permissioncontroller:id/permission_allow_button
    ...    id=com.android.permissioncontroller:id/permission_allow_always_button

    FOR    ${locator}    IN    @{perm_btn_locators}
        ${count}=    Get Element Count Safe    ${locator}
        IF    ${count} > 0
            Click Element Safe    ${locator}
            Log    Clicked permission button: ${locator}    console=yes
            Sleep    1s
            BREAK
        END
    END
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Permission button click took ${step_elapsed}ms    console=yes

    # Wait for app to stabilize after permission handling
    Sleep    2s    Wait for app to stabilize

    Log Step End    Handle Permission Dialog    ${phase_start}

# ==============================================================================
# MAIN TEST FLOW - BASED ON basetest.py
# ==============================================================================

Find Longitude Element
    [Documentation]    Find and interact with longitude element
    ${phase_start}=    Log Step Start    Find Longitude Element

    ${substep_ts}=    Log Substep    Finding longitude element    ${phase_start}
    ${element}=    Get WebElement Safe    ${LOC_LONGITUDE}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find longitude element took ${step_elapsed}ms    console=yes

    RETURN    ${element}
    Log Step End    Find Longitude Element    ${phase_start}

Repeated Element Checks
    [Documentation]    Perform repeated element checks (10 iterations)
    [Arguments]    ${element}
    ${phase_start}=    Log Step Start    Repeated Element Checks (10x)

    FOR    ${x}    IN RANGE    10
        ${substep_ts}=    Log Substep    Iteration ${x+1}: Find longitude    ${phase_start}
        ${found}=    Get Element Count Safe    ${LOC_LONGITUDE}
        ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
        Log    [TIMING] Find longitude iteration ${x+1} took ${step_elapsed}ms    console=yes

        ${substep_ts}=    Log Substep    Iteration ${x+1}: Check is_displayed    ${phase_start}
        ${is_displayed}=    Check Element Displayed Safe    ${LOC_LONGITUDE}
        ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
        Log    [TIMING] is_displayed check took ${step_elapsed}ms - result: ${is_displayed}    console=yes

        ${substep_ts}=    Log Substep    Iteration ${x+1}: Check is_enabled    ${phase_start}
        ${is_enabled}=    Check Element Enabled Safe    ${LOC_LONGITUDE}
        ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
        Log    [TIMING] is_enabled check took ${step_elapsed}ms - result: ${is_enabled}    console=yes

        ${substep_ts}=    Log Substep    Iteration ${x+1}: Find URL elements    ${phase_start}
        ${url_elements}=    Get WebElements Safe    ${LOC_URL_FIELD}
        ${url_count}=    Get Length    ${url_elements}
        ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
        Log    [TIMING] Find URL elements took ${step_elapsed}ms - count: ${url_count}    console=yes
    END

    Log Step End    Repeated Element Checks (10x)    ${phase_start}

Click And Input URL
    [Documentation]    Click longitude, then input URL in URL field
    ${phase_start}=    Log Step Start    Click And Input URL

    # Click longitude element
    ${substep_ts}=    Log Substep    Clicking longitude element    ${phase_start}
    Click Element Safe    ${LOC_LONGITUDE}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Click longitude took ${step_elapsed}ms    console=yes

    # Find and click URL field
    ${substep_ts}=    Log Substep    Finding URL field    ${phase_start}
    ${url_element}=    Get WebElement Safe    ${LOC_URL_FIELD}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find URL field took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Clicking URL field    ${phase_start}
    Click Element Safe    ${LOC_URL_FIELD}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Click URL field took ${step_elapsed}ms    console=yes

    # Input URL
    ${substep_ts}=    Log Substep    Inputting URL text    ${phase_start}
    Input Text    ${LOC_URL_FIELD}    ${TEST_URL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Input URL took ${step_elapsed}ms    console=yes

    Log Step End    Click And Input URL    ${phase_start}

Execute Device Info
    [Documentation]    Execute mobile: deviceInfo script
    ${phase_start}=    Log Step Start    Execute Device Info

    ${substep_ts}=    Log Substep    Executing mobile: deviceInfo    ${phase_start}
    ${device_info}=    Execute Script    mobile: deviceInfo
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Execute deviceInfo took ${step_elapsed}ms    console=yes
    Log    Device Info: ${device_info}    console=yes

    Log Step End    Execute Device Info    ${phase_start}
    RETURN    ${device_info}

Get URL Element Text
    [Documentation]    Get text from URL element
    ${phase_start}=    Log Step Start    Get URL Element Text

    ${substep_ts}=    Log Substep    Getting URL element text    ${phase_start}
    ${element_text}=    Get Element Text Safe    ${LOC_URL_FIELD}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Get text took ${step_elapsed}ms - text: ${element_text}    console=yes

    Log Step End    Get URL Element Text    ${phase_start}
    RETURN    ${element_text}

Get App Contexts
    [Documentation]    Get available contexts
    ${phase_start}=    Log Step Start    Get App Contexts

    ${substep_ts}=    Log Substep    Getting contexts    ${phase_start}
    ${contexts}=    AppiumLibrary.Get Contexts
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Get contexts took ${step_elapsed}ms - contexts: ${contexts}    console=yes

    Log Step End    Get App Contexts    ${phase_start}
    RETURN    ${contexts}

Check Go Button And Screenshot
    [Documentation]    Check Go button is enabled and take screenshot
    ${phase_start}=    Log Step Start    Check Go Button And Screenshot

    ${substep_ts}=    Log Substep    Finding Go button    ${phase_start}
    ${go_element}=    Get WebElement Safe    ${LOC_GO_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find Go button took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Checking Go button enabled    ${phase_start}
    ${is_enabled}=    Check Element Enabled Safe    ${LOC_GO_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Check enabled took ${step_elapsed}ms - enabled: ${is_enabled}    console=yes

    ${substep_ts}=    Log Substep    Taking screenshot    ${phase_start}
    ${screenshot}=    Capture Page Screenshot
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot took ${step_elapsed}ms    console=yes

    Log Step End    Check Go Button And Screenshot    ${phase_start}
    RETURN    ${is_enabled}

Clear URL Field
    [Documentation]    Clear the URL field and get attribute
    ${phase_start}=    Log Step Start    Clear URL Field

    ${substep_ts}=    Log Substep    Finding URL element    ${phase_start}
    ${element}=    Get WebElement Safe    ${LOC_URL_FIELD}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find element took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Clearing URL field    ${phase_start}
    Clear Text    ${LOC_URL_FIELD}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Clear text took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Setting implicit wait    ${phase_start}
    Set Appium Timeout    ${IMPLICIT_WAIT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Set implicit wait took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Getting name attribute    ${phase_start}
    ${attr_value}=    Get Element Attribute Safe    ${LOC_URL_FIELD}    name
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Get attribute took ${step_elapsed}ms - name: ${attr_value}    console=yes

    Log Step End    Clear URL Field    ${phase_start}
    RETURN    ${attr_value}

Perform Touch Actions
    [Documentation]    Perform touch actions on element
    ${phase_start}=    Log Step Start    Perform Touch Actions

    # Get element rect
    ${substep_ts}=    Log Substep    Getting element rect    ${phase_start}
    ${element}=    Get WebElement    ${LOC_URL_FIELD}
    ${location}=    Get Element Location    ${LOC_URL_FIELD}
    ${size}=    Get Element Size    ${LOC_URL_FIELD}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Get rect took ${step_elapsed}ms - location: ${location}, size: ${size}    console=yes

    # Tap at specific location
    ${substep_ts}=    Log Substep    Performing tap at (100, 200)    ${phase_start}
    Tap    ${NONE}    100    200
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Tap took ${step_elapsed}ms    console=yes

    Log Step End    Perform Touch Actions    ${phase_start}

Get Window Info
    [Documentation]    Get window rect and page source
    ${phase_start}=    Log Step Start    Get Window Info

    ${substep_ts}=    Log Substep    Getting window size    ${phase_start}
    ${width}=    Get Window Width
    ${height}=    Get Window Height
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Get window size took ${step_elapsed}ms - ${width}x${height}    console=yes

    ${substep_ts}=    Log Substep    Getting page source    ${phase_start}
    ${page_source}=    Get Source
    ${source_length}=    Get Length    ${page_source}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Get page source took ${step_elapsed}ms - length: ${source_length} chars    console=yes

    Log Step End    Get Window Info    ${phase_start}
    RETURN    ${width}    ${height}

Perform Long Press
    [Documentation]    Perform long press action using mobile: longClickGesture
    ${phase_start}=    Log Step Start    Perform Long Press

    ${substep_ts}=    Log Substep    Performing long press at (100, 200)    ${phase_start}
    # Use mobile: longClickGesture which is the W3C replacement for deprecated Long Press
    &{long_press_params}=    Create Dictionary    x=100    y=200    duration=${LONG_PRESS_DURATION}
    ${status}=    Run Keyword And Return Status    Execute Script    mobile: longClickGesture    &{long_press_params}
    IF    not ${status}
        # Fallback: use Tap as alternative
        Log    Long press gesture failed, using Tap as fallback    console=yes
        Tap    ${NONE}    100    200
    END
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Long press took ${step_elapsed}ms    console=yes

    Log Step End    Perform Long Press    ${phase_start}

App Lifecycle Operations
    [Documentation]    Perform app terminate, activate, and orientation change
    ${phase_start}=    Log Step Start    App Lifecycle Operations

    ${substep_ts}=    Log Substep    Switching to NATIVE_APP context    ${phase_start}
    Switch To Context    NATIVE_APP
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Switch context took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Terminating app    ${phase_start}
    Terminate Application    ${APP_PACKAGE}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Terminate app took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Activating app    ${phase_start}
    Activate Application    ${APP_PACKAGE}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Activate app took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Setting orientation to portrait    ${phase_start}
    # Use mobile: setOrientation since Set Orientation is not available in AppiumLibrary
    &{orientation_params}=    Create Dictionary    orientation=portrait
    ${status}=    Run Keyword And Return Status    Execute Script    mobile: setOrientation    &{orientation_params}
    IF    not ${status}
        # Fallback: try Portrait keyword if available
        ${fallback_status}=    Run Keyword And Return Status    Portrait
        Log    Orientation set via fallback: ${fallback_status}    console=yes
    END
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Set orientation took ${step_elapsed}ms    console=yes

    Log Step End    App Lifecycle Operations    ${phase_start}

# ==============================================================================
# HELPER KEYWORDS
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

Check Element Visible Safe
    [Documentation]    Safely checks if element is visible, returns 'false' on failure
    [Arguments]    ${locator}
    ${status}    ${result}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    displayed
    IF    '${status}' == 'PASS'
        RETURN    ${result}
    ELSE
        RETURN    false
    END

Check Element Displayed Safe
    [Documentation]    Safely checks if element is displayed, returns 'false' on failure
    [Arguments]    ${locator}
    ${status}    ${result}=    Run Keyword And Ignore Error    Element Should Be Visible    ${locator}
    IF    '${status}' == 'PASS'
        RETURN    true
    ELSE
        RETURN    false
    END

Check Element Enabled Safe
    [Documentation]    Safely checks if element is enabled, returns 'false' on failure
    [Arguments]    ${locator}
    ${status}    ${result}=    Run Keyword And Ignore Error    Element Should Be Enabled    ${locator}
    IF    '${status}' == 'PASS'
        RETURN    true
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

Get WebElement Safe
    [Documentation]    Safely gets web element, returns None on failure
    [Arguments]    ${locator}
    ${status}    ${element}=    Run Keyword And Ignore Error    Get WebElement    ${locator}
    IF    '${status}' == 'PASS'
        RETURN    ${element}
    ELSE
        RETURN    ${NONE}
    END

Get WebElements Safe
    [Documentation]    Safely gets web elements, returns empty list on failure
    [Arguments]    ${locator}
    ${status}    ${elements}=    Run Keyword And Ignore Error    Get WebElements    ${locator}
    IF    '${status}' == 'PASS'
        RETURN    ${elements}
    ELSE
        RETURN    @{EMPTY}
    END

Clear And Input Text Safe
    [Documentation]    Safely clears and inputs text
    [Arguments]    ${locator}    ${text}
    Run Keyword And Ignore Error    Clear Text    ${locator}
    Sleep    0.3
    ${status}=    Run Keyword And Return Status    Input Text    ${locator}    ${text}
    IF    not ${status}
        Log    Input text failed for ${locator}    console=yes
    END

Hide Keyboard Safe
    [Documentation]    Safely hides keyboard
    ${status}=    Run Keyword And Return Status    Hide Keyboard
    IF    not ${status}
        Run Keyword And Ignore Error    Execute Script    mobile: hideKeyboard
    END

# ==============================================================================
# MAIN TEST KEYWORD
# ==============================================================================

Run LT Android Test Suite
    [Documentation]    Runs the complete Android test suite based on basetest.py
    [Arguments]    ${iterations}=${NUM_ITERATIONS}
    ${suite_start}=    Get Timestamp

    FOR    ${i}    IN RANGE    ${iterations}
        Log    \n========== ITERATION ${i + 1}/${iterations} ==========    console=yes

        # Handle permission dialog
        Handle Permission Dialog

        # Find longitude element
        ${element}=    Find Longitude Element

        # Perform repeated element checks (10x)
        Repeated Element Checks    ${element}

        # Click and input URL
        Click And Input URL

        # Execute device info
        ${device_info}=    Execute Device Info

        # Get URL element text
        ${url_text}=    Get URL Element Text

        # Get contexts
        ${contexts}=    Get App Contexts

        # Check Go button and take screenshot
        ${go_enabled}=    Check Go Button And Screenshot

        # Clear URL field
        ${attr_value}=    Clear URL Field

        # Perform touch actions
        Perform Touch Actions

        # Get window info
        ${width}    ${height}=    Get Window Info

        # Perform long press
        Perform Long Press

        # Get page source again
        ${page_source}=    Get Source
        ${source_length}=    Get Length    ${page_source}
        Log    Page source length: ${source_length} chars    console=yes

        # App lifecycle operations (only if more than 1 iteration)
        IF    ${iterations} > 1
            App Lifecycle Operations
        END
    END

    ${suite_elapsed}=    Get Elapsed Ms    ${suite_start}
    Log    \n    console=yes
    Log    ========================================    console=yes
    Log    LT ANDROID SESSION COMPLETE    console=yes
    Log    Total Suite Execution Time: ${suite_elapsed}ms (${suite_elapsed / 1000}s)    console=yes
    Log    Iterations completed: ${iterations}    console=yes
    Log    ========================================    console=yes
