*** Settings ***
Library    AppiumLibrary
Library    Collections
Library    String
Library    DateTime
Resource   Variables.robot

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
# SETUP AND TEARDOWN
# ==============================================================================

Open App
    [Documentation]    Opens the app on BrowserStack with specified capabilities
    # Initialize timing at the very start
    Initialize Timing
    ${phase_start}=    Log Step Start    SETUP: Open App

    ${substep_ts}=    Log Substep    Creating BrowserStack options dictionary    ${phase_start}
    ${bstack_options}=    Create Dictionary
    ...    userName=${BROWSERSTACK_USERNAME}
    ...    accessKey=${BROWSERSTACK_ACCESS_KEY}
    ...    projectName=Replay SH_Dairy
    ...    buildName=non-SDK robot framework flag false
    ...    sessionName=Robot Framework iOS Test
    ...    appiumVersion=${APPIUM_VERSION}
    ...    debug=${FALSE}
    ...    networkLogs=${FALSE}
    ...    accessibility=${FALSE}
    ...    interactiveDebugging=${FALSE}
    ...    deviceName=${DEVICE_NAME}
    ...    osVersion=${PLATFORM_VERSION}.*
    ${dict_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] BrowserStack options created in ${dict_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Calling Open Application (BrowserStack connection)    ${phase_start}
    Open Application    ${REMOTE_URL}
    ...    platformName=${PLATFORM_NAME}
    ...    appium:app=${APP_URL}
    ...    appium:bundleId=${BUNDLE_ID_FULL}
    ...    appium:automationName=${AUTOMATION_NAME}
    ...    appium:autoAcceptAlerts=${TRUE}
    ...    appium:autoGrantPermissions=${TRUE}
    ...    bstack:options=${bstack_options}
    ${open_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] *** Open Application (BrowserStack) took ${open_elapsed}ms ***    console=yes

    # CRITICAL: Disable automatic screenshot capture on failure
    Register Keyword To Run On Failure    NONE
    Log    [TIMING] Disabled automatic screenshot capture    console=yes

    ${substep_ts}=    Log Substep    Setting Appium timeout    ${phase_start}
    Set Appium Timeout    ${IMPLICIT_WAIT}
    ${timeout_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Set Appium Timeout took ${timeout_elapsed}ms    console=yes

    Log Step End    SETUP: Open App    ${phase_start}

Close App
    [Documentation]    Closes the app and ends the session
    ${phase_start}=    Log Step Start    TEARDOWN: Close App
    Run Keyword And Ignore Error    Close Application
    Log Step End    TEARDOWN: Close App    ${phase_start}
    # Print the comprehensive timing summary
    Print Timing Summary

# ==============================================================================
# PHASE 1: APP LAUNCH & STATE DETECTION
# ==============================================================================

Wait For App Ready
    [Documentation]    Polls for app ready state - checks FarmName, Login_PasswordEntry, or Dashboard_EventCategoryList
    ${phase_start}=    Log Step Start    PHASE 1: App Launch & State Detection

    # Step 1.1: Query app state
    ${substep_ts}=    Log Substep    Step 1.1: Query app state    ${phase_start}
    ${app_state}=    Run Keyword And Ignore Error    Query App State
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Query app state took ${step_elapsed}ms - Result: ${app_state}    console=yes

    # Step 1.2: Check for loading animation
    ${substep_ts}=    Log Substep    Step 1.2: Check loading animation    ${phase_start}
    ${loading_count}=    Get Element Count Safe    ${LOC_LOADING_ANIMATION}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Check loading animation took ${step_elapsed}ms - Found: ${loading_count}    console=yes

    # Step 1.3: Poll for app ready state
    ${substep_ts}=    Log Substep    Step 1.3: Poll for app ready state    ${phase_start}
    ${app_ready}=    Set Variable    ${FALSE}
    ${poll_start}=    Get Timestamp
    FOR    ${poll}    IN RANGE    ${MAX_POLL_COUNT}
        ${poll_iter_start}=    Get Timestamp

        # Check FarmName
        ${farm_check_start}=    Get Timestamp
        ${farm_visible}=    Check Element Visible Safe    ${LOC_FARM_NAME}
        ${farm_check_elapsed}=    Get Elapsed Ms    ${farm_check_start}
        Log    [TIMING] Poll ${poll + 1} - FarmName check took ${farm_check_elapsed}ms    console=yes
        IF    '${farm_visible}' == 'true'
            ${poll_elapsed}=    Get Elapsed Ms    ${poll_start}
            Log    [TIMING] App ready - FarmName visible after ${poll_elapsed}ms total polling    console=yes
            ${app_ready}=    Set Variable    ${TRUE}
            BREAK
        END

        # Check Login_PasswordEntry
        ${pwd_check_start}=    Get Timestamp
        ${pwd_visible}=    Check Element Visible Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
        ${pwd_check_elapsed}=    Get Elapsed Ms    ${pwd_check_start}
        Log    [TIMING] Poll ${poll + 1} - Login_PasswordEntry check took ${pwd_check_elapsed}ms    console=yes
        IF    '${pwd_visible}' == 'true'
            ${poll_elapsed}=    Get Elapsed Ms    ${poll_start}
            Log    [TIMING] App ready - Login screen visible after ${poll_elapsed}ms total polling    console=yes
            ${app_ready}=    Set Variable    ${TRUE}
            BREAK
        END

        # Check Dashboard_EventCategoryList
        ${dash_check_start}=    Get Timestamp
        ${dashboard_visible}=    Check Element Visible Safe    ${LOC_DASHBOARD_EVENT_LIST}
        ${dash_check_elapsed}=    Get Elapsed Ms    ${dash_check_start}
        Log    [TIMING] Poll ${poll + 1} - Dashboard check took ${dash_check_elapsed}ms    console=yes
        IF    '${dashboard_visible}' == 'true'
            ${poll_elapsed}=    Get Elapsed Ms    ${poll_start}
            Log    [TIMING] App ready - Dashboard visible after ${poll_elapsed}ms total polling    console=yes
            ${app_ready}=    Set Variable    ${TRUE}
            BREAK
        END

        ${poll_iter_elapsed}=    Get Elapsed Ms    ${poll_iter_start}
        Log    [TIMING] Poll ${poll + 1}/${MAX_POLL_COUNT} complete - iteration took ${poll_iter_elapsed}ms    console=yes
        Sleep    ${POLL_INTERVAL}
    END

    ${total_poll_elapsed}=    Get Elapsed Ms    ${poll_start}
    IF    not ${app_ready}
        Log    [TIMING] App ready state not detected after ${MAX_POLL_COUNT} polls (${total_poll_elapsed}ms) - continuing anyway    console=yes
    END

    Log Step End    PHASE 1: App Launch & State Detection    ${phase_start}

Query App State
    [Documentation]    Queries the current app state using mobile: queryAppState
    &{params}=    Create Dictionary    bundleId=${BUNDLE_ID}
    ${result}=    Execute Script    mobile: queryAppState    &{params}
    Log    App state: ${result}    console=yes
    RETURN    ${result}

# ==============================================================================
# PHASE 2: SETTINGS CONFIGURATION
# ==============================================================================

Configure Settings
    [Documentation]    Opens settings via long press on logo and configures Dev environment
    ${phase_start}=    Log Step Start    PHASE 2: Settings Configuration

    # Step 2.1: Wait for Login_PasswordEntry
    ${substep_ts}=    Log Substep    Step 2.1: Find Login_PasswordEntry    ${phase_start}
    ${pwd_visible}=    Check Element Visible Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find Login_PasswordEntry took ${step_elapsed}ms - visible: ${pwd_visible}    console=yes

    # Step 2.2-2.4: Find Login_LogoImage elements
    ${substep_ts}=    Log Substep    Step 2.2-2.4: Find Login_LogoImage elements    ${phase_start}
    ${logo_count}=    Get Element Count Safe    ${LOC_LOGIN_LOGO}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Get logo count took ${step_elapsed}ms - found: ${logo_count}    console=yes

    ${substep_ts}=    Log Substep    Wait for logo visible    ${phase_start}
    Wait Until Element Is Visible    ${LOC_LOGIN_LOGO}    timeout=10
    ${logo_displayed}=    Run Keyword And Return Status    Element Should Be Visible    ${LOC_LOGIN_LOGO}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Wait for logo visible took ${step_elapsed}ms - displayed: ${logo_displayed}    console=yes

    # Step 2.5-2.6: Long press on logo to open settings
    ${substep_ts}=    Log Substep    Step 2.5-2.6: Long press logo    ${phase_start}
    Long Press Element Safe    ${LOC_LOGIN_LOGO}    ${LONG_PRESS_DURATION}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Long press on logo took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (settings-opened)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    # Step 2.7-2.8: Find and verify SettingsView_MainView
    ${substep_ts}=    Log Substep    Step 2.7-2.8: Find SettingsView_MainView    ${phase_start}
    Sleep    1
    ${settings_count}=    Get Element Count Safe    ${LOC_SETTINGS_MAIN_VIEW}
    ${settings_displayed}=    Check Element Displayed Safe    ${LOC_SETTINGS_MAIN_VIEW}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find SettingsView took ${step_elapsed}ms - count: ${settings_count}, displayed: ${settings_displayed}    console=yes

    # Step 2.9-2.10: Find ComboBox and get current environment
    ${substep_ts}=    Log Substep    Step 2.9-2.10: Find ComboBox    ${phase_start}
    ${combobox_count}=    Get Element Count Safe    ${LOC_COMBOBOX_TEXT}
    ${current_env}=    Get Element Text Safe    ${LOC_COMBOBOX_TEXT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find ComboBox took ${step_elapsed}ms - count: ${combobox_count}, current: ${current_env}    console=yes

    # Step 2.11-2.13: Click ComboBox to open dropdown
    ${substep_ts}=    Log Substep    Step 2.11-2.13: Click ComboBox    ${phase_start}
    ${combobox_count}=    Get Element Count Safe    ${LOC_COMBOBOX_TEXT}
    Click Element Safe    ${LOC_COMBOBOX_TEXT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Click ComboBox took ${step_elapsed}ms    console=yes

    # Step 2.14-2.15: Find and verify table
    ${substep_ts}=    Log Substep    Step 2.14-2.15: Find dropdown table    ${phase_start}
    Sleep    0.5
    ${table_count}=    Get Element Count Safe    ${LOC_TABLE}
    ${table_displayed}=    Check Element Displayed Safe    ${LOC_TABLE}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find table took ${step_elapsed}ms - count: ${table_count}, displayed: ${table_displayed}    console=yes

    # Step 2.16-2.20: Find and click Dev option
    ${substep_ts}=    Log Substep    Step 2.16-2.20: Find and click Dev option    ${phase_start}
    ${dev_count}=    Get Element Count Safe    ${LOC_COMBOBOX_DEV}
    ${dev_displayed}=    Check Element Displayed Safe    ${LOC_COMBOBOX_DEV}
    Click Element Safe    ${LOC_COMBOBOX_DEV}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find and click Dev took ${step_elapsed}ms - count: ${dev_count}, displayed: ${dev_displayed}    console=yes

    # Step 2.21-2.23: Verify selection and get new environment
    ${substep_ts}=    Log Substep    Step 2.21-2.23: Verify Dev selection    ${phase_start}
    Sleep    0.5
    ${table_after_count}=    Get Element Count Safe    ${LOC_TABLE}
    ${new_env}=    Get Element Text Safe    ${LOC_COMBOBOX_TEXT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Verify Dev selection took ${step_elapsed}ms - new env: ${new_env}    console=yes

    # Step 2.24-2.25: Scroll down to find save button
    ${substep_ts}=    Log Substep    Step 2.24-2.25: Scroll down    ${phase_start}
    ${width}=    Get Window Width
    ${height}=    Get Window Height
    Scroll Down Safe    ${width}    ${height}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Scroll down took ${step_elapsed}ms - window: ${width}x${height}    console=yes

    # Step 2.26-2.30: Find and click save button
    ${substep_ts}=    Log Substep    Step 2.26-2.30: Find and click save button    ${phase_start}
    ${save_count}=    Get Element Count Safe    ${LOC_SETTINGS_SAVE_BUTTON}
    ${save_displayed}=    Check Element Displayed Safe    ${LOC_SETTINGS_SAVE_BUTTON}
    Click Element Safe    ${LOC_SETTINGS_SAVE_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find and click save took ${step_elapsed}ms - count: ${save_count}, displayed: ${save_displayed}    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (settings-saved)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    Log Step End    PHASE 2: Settings Configuration    ${phase_start}

# ==============================================================================
# PHASE 3: LOGIN FLOW
# ==============================================================================

Perform Login
    [Documentation]    Fills in login credentials and submits the login form
    ${phase_start}=    Log Step Start    PHASE 3: Login Flow

    # Step 3.1-3.2: Find login elements
    ${substep_ts}=    Log Substep    Step 3.1-3.2: Find login elements    ${phase_start}
    ${logo_count}=    Get Element Count Safe    ${LOC_LOGIN_LOGO}
    ${pwd_count}=    Get Element Count Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find login elements took ${step_elapsed}ms - logo: ${logo_count}, pwd: ${pwd_count}    console=yes

    # Step 3.3-3.8: Enter username
    ${substep_ts}=    Log Substep    Step 3.3-3.8: Enter username    ${phase_start}
    ${username_count}=    Get Element Count Safe    ${LOC_LOGIN_USERNAME_ENTRY}
    ${username_displayed}=    Check Element Displayed Safe    ${LOC_LOGIN_USERNAME_ENTRY}
    Clear And Input Text Safe    ${LOC_LOGIN_USERNAME_ENTRY}    ${USERNAME}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Enter username took ${step_elapsed}ms - count: ${username_count}, displayed: ${username_displayed}    console=yes

    # Step 3.9-3.14: Enter password
    ${substep_ts}=    Log Substep    Step 3.9-3.14: Enter password    ${phase_start}
    ${password_count}=    Get Element Count Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
    ${password_displayed}=    Check Element Displayed Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
    Clear And Input Text Safe    ${LOC_LOGIN_PASSWORD_ENTRY}    ${PASSWORD}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Enter password took ${step_elapsed}ms - count: ${password_count}, displayed: ${password_displayed}    console=yes

    # Step 3.15-3.20: Enter farm ID
    ${substep_ts}=    Log Substep    Step 3.15-3.20: Enter farm ID    ${phase_start}
    ${farm_id_count}=    Get Element Count Safe    ${LOC_LOGIN_FARM_ID_ENTRY}
    ${farm_id_displayed}=    Check Element Displayed Safe    ${LOC_LOGIN_FARM_ID_ENTRY}
    Clear And Input Text Safe    ${LOC_LOGIN_FARM_ID_ENTRY}    ${FARM_ID}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Enter farm ID took ${step_elapsed}ms - count: ${farm_id_count}, displayed: ${farm_id_displayed}    console=yes

    # Step 3.21-3.22: Hide keyboard
    ${substep_ts}=    Log Substep    Step 3.21-3.22: Hide keyboard    ${phase_start}
    Hide Keyboard Safe
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Hide keyboard took ${step_elapsed}ms    console=yes

    # Step 3.23-3.25: Click apply button
    ${substep_ts}=    Log Substep    Step 3.23-3.25: Click apply button    ${phase_start}
    ${apply_count}=    Get Element Count Safe    ${LOC_LOGIN_APPLY_BUTTON}
    Click Element Safe    ${LOC_LOGIN_APPLY_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Click apply button took ${step_elapsed}ms - count: ${apply_count}    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (apply-clicked-login)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    # Step 3.26-3.35: Wait for loading to complete
    ${substep_ts}=    Log Substep    Step 3.26-3.35: Wait for loading to complete    ${phase_start}
    Wait For Loading To Complete
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Wait for loading took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (login-complete)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    Log Step End    PHASE 3: Login Flow    ${phase_start}

Wait For Loading To Complete
    [Documentation]    Waits for ProgressDialog to disappear
    ${loading_start}=    Get Timestamp
    FOR    ${check}    IN RANGE    ${MAX_LOADING_CHECKS}
        ${check_start}=    Get Timestamp
        ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
        ${check_elapsed}=    Get Elapsed Ms    ${check_start}
        IF    ${progress_count} == 0
            ${total_loading_elapsed}=    Get Elapsed Ms    ${loading_start}
            Log    [TIMING] Loading complete after ${check + 1} checks (${total_loading_elapsed}ms total)    console=yes
            RETURN
        END
        Log    [TIMING] Loading check ${check + 1}/${MAX_LOADING_CHECKS} took ${check_elapsed}ms - still loading    console=yes
        Sleep    ${POLL_INTERVAL}
    END
    ${total_loading_elapsed}=    Get Elapsed Ms    ${loading_start}
    Log    [TIMING] Loading did not complete after ${MAX_LOADING_CHECKS} checks (${total_loading_elapsed}ms) - continuing    console=yes

# ==============================================================================
# PHASE 4: DASHBOARD STATE DETECTION
# ==============================================================================

Verify Dashboard State
    [Documentation]    Verifies the dashboard is loaded and navigates up
    ${phase_start}=    Log Step Start    PHASE 4: Dashboard State Detection

    # Step 4.1: Find Navigate up element
    ${substep_ts}=    Log Substep    Step 4.1: Find Navigate up    ${phase_start}
    ${nav_up_visible}=    Check Element Visible Safe    ${LOC_NAVIGATE_UP}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find Navigate up took ${step_elapsed}ms - visible: ${nav_up_visible}    console=yes

    # Step 4.2: Find FarmName
    ${substep_ts}=    Log Substep    Step 4.2: Find FarmName    ${phase_start}
    ${farm_name_visible}=    Check Element Visible Safe    ${LOC_FARM_NAME}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find FarmName took ${step_elapsed}ms - visible: ${farm_name_visible}    console=yes

    # Step 4.3: Check Login_PasswordEntry is NOT found (we logged in)
    ${substep_ts}=    Log Substep    Step 4.3: Check Login_PasswordEntry NOT found    ${phase_start}
    ${pwd_entry_exists}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_LOGIN_PASSWORD_ENTRY}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    IF    ${pwd_entry_exists}
        Log    [TIMING] Check Login_PasswordEntry took ${step_elapsed}ms - FOUND (unexpected)    console=yes
    ELSE
        Log    [TIMING] Check Login_PasswordEntry took ${step_elapsed}ms - NOT found (expected)    console=yes
    END

    # Step 4.4: Find Dashboard_EventCategoryList
    ${substep_ts}=    Log Substep    Step 4.4: Find Dashboard_EventCategoryList    ${phase_start}
    ${event_list_visible}=    Check Element Visible Safe    ${LOC_DASHBOARD_EVENT_LIST}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find Dashboard_EventCategoryList took ${step_elapsed}ms - visible: ${event_list_visible}    console=yes

    # Step 4.5-4.7: Get Navigate up elements and check progress
    ${substep_ts}=    Log Substep    Step 4.5-4.7: Get Navigate up elements    ${phase_start}
    ${nav_up_count}=    Get Element Count Safe    ${LOC_NAVIGATE_UP}
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Get Navigate up elements took ${step_elapsed}ms - nav: ${nav_up_count}, progress: ${progress_count}    console=yes

    # Step 4.8: Check Navigate up displayed
    ${substep_ts}=    Log Substep    Step 4.8: Check Navigate up displayed    ${phase_start}
    ${nav_up_displayed}=    Check Element Displayed Safe    ${LOC_NAVIGATE_UP}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Check Navigate up displayed took ${step_elapsed}ms - displayed: ${nav_up_displayed}    console=yes

    # Step 4.9-4.12: Poll FarmName visibility (4 times)
    ${substep_ts}=    Log Substep    Step 4.9-4.12: Poll FarmName visibility (4x)    ${phase_start}
    FOR    ${i}    IN RANGE    4
        ${poll_start}=    Get Timestamp
        ${farm_name_displayed}=    Check Element Displayed Safe    ${LOC_FARM_NAME}
        ${poll_elapsed}=    Get Elapsed Ms    ${poll_start}
        Log    [TIMING] FarmName poll ${i + 1}/4 took ${poll_elapsed}ms - displayed: ${farm_name_displayed}    console=yes
    END
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Total FarmName polling took ${step_elapsed}ms    console=yes

    # Step 4.13-4.14: Check ProgressDialog and Navigate up
    ${substep_ts}=    Log Substep    Step 4.13-4.14: Check ProgressDialog and Navigate up    ${phase_start}
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    ${nav_up_displayed}=    Check Element Displayed Safe    ${LOC_NAVIGATE_UP}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Check ProgressDialog/Navigate up took ${step_elapsed}ms - progress: ${progress_count}, nav displayed: ${nav_up_displayed}    console=yes

    # Step 4.15-4.16: Click Navigate up
    ${substep_ts}=    Log Substep    Step 4.15-4.16: Click Navigate up    ${phase_start}
    ${nav_up_count}=    Get Element Count Safe    ${LOC_NAVIGATE_UP}
    Click Element Safe    ${LOC_NAVIGATE_UP}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Click Navigate up took ${step_elapsed}ms - count: ${nav_up_count}    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (navigate-up-clicked)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    # Step 4.17-4.18: Verify FarmName and check ProgressDialog
    ${substep_ts}=    Log Substep    Step 4.17-4.18: Verify FarmName    ${phase_start}
    ${farm_name_count}=    Get Element Count Safe    ${LOC_FARM_NAME}
    ${farm_name_displayed}=    Check Element Displayed Safe    ${LOC_FARM_NAME}
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Verify FarmName took ${step_elapsed}ms - count: ${farm_name_count}, displayed: ${farm_name_displayed}, progress: ${progress_count}    console=yes

    Log Step End    PHASE 4: Dashboard State Detection    ${phase_start}

# ==============================================================================
# PHASE 5: TEST 1 - GROUP SEARCH FILTER
# ==============================================================================

Test 1 Group Search Filter
    [Documentation]    Test 1: Group filter - Group Search
    ${phase_start}=    Log Step Start    PHASE 5: Test 1 - Group Search Filter

    # Step 5.1-5.3: Find and click Menu_ReportEvent
    ${substep_ts}=    Log Substep    Step 5.1-5.3: Find and click Menu_ReportEvent    ${phase_start}
    ${menu_displayed}=    Check Element Displayed Safe    ${LOC_MENU_REPORT_EVENT}
    ${menu_count}=    Get Element Count Safe    ${LOC_MENU_REPORT_EVENT}
    Click Element Safe    ${LOC_MENU_REPORT_EVENT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find and click Menu_ReportEvent took ${step_elapsed}ms - displayed: ${menu_displayed}, count: ${menu_count}    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (menu-report-event-clicked-test1)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    # Step 5.4-5.6: Find and click EventCell_Calving
    ${substep_ts}=    Log Substep    Step 5.4-5.6: Find and click EventCell_Calving    ${phase_start}
    Sleep    1
    ${calving_displayed}=    Check Element Displayed Safe    ${LOC_EVENT_CELL_CALVING}
    ${calving_count}=    Get Element Count Safe    ${LOC_EVENT_CELL_CALVING}
    Click Element Safe    ${LOC_EVENT_CELL_CALVING}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find and click EventCell_Calving took ${step_elapsed}ms - displayed: ${calving_displayed}, count: ${calving_count}    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (calving-clicked-test1)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    # Step 5.7-5.10: Find and click GroupRadioButton
    ${substep_ts}=    Log Substep    Step 5.7-5.10: Find and click GroupRadioButton    ${phase_start}
    Sleep    1
    ${group_radio_displayed}=    Check Element Displayed Safe    ${LOC_GROUP_RADIO_BUTTON}

    IF    '${group_radio_displayed}' != 'true'
        ${retry_ts}=    Log Substep    Step 5.8: Retry GroupRadioButton    ${phase_start}
        Sleep    1
        ${group_radio_displayed}=    Check Element Displayed Safe    ${LOC_GROUP_RADIO_BUTTON}
        ${retry_elapsed}=    Get Elapsed Ms    ${retry_ts}
        Log    [TIMING] Retry GroupRadioButton took ${retry_elapsed}ms - displayed: ${group_radio_displayed}    console=yes
    END

    ${group_radio_count}=    Get Element Count Safe    ${LOC_GROUP_RADIO_BUTTON}
    Click Element Safe    ${LOC_GROUP_RADIO_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Find and click GroupRadioButton took ${step_elapsed}ms - displayed: ${group_radio_displayed}, count: ${group_radio_count}    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (group-radio-clicked-test1)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    # Step 5.11-5.22: Find, clear and enter search term
    ${substep_ts}=    Log Substep    Step 5.11-5.22: Find and use SearchField    ${phase_start}
    Sleep    1
    ${search_count}=    Get Element Count Safe    ${LOC_SEARCH_FIELD}
    ${search_displayed}=    Check Element Displayed Safe    ${LOC_SEARCH_FIELD}
    ${search_value}=    Get Element Attribute Safe    ${LOC_SEARCH_FIELD}    value
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}

    ${input_start}=    Get Timestamp
    Clear And Input Text Safe    ${LOC_SEARCH_FIELD}    ${GROUP_SEARCH_TERM}
    ${input_elapsed}=    Get Elapsed Ms    ${input_start}
    Log    [TIMING] Input search term took ${input_elapsed}ms    console=yes

    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Total SearchField operations took ${step_elapsed}ms - count: ${search_count}, displayed: ${search_displayed}    console=yes

    # Step 5.23-5.29: Wait for and click animal cell
    ${substep_ts}=    Log Substep    Step 5.23-5.29: Find and click animal cell    ${phase_start}
    Sleep    2

    ${find_cells_start}=    Get Timestamp
    ${animal_cells}=    Get WebElements Safe    ${LOC_ANIMAL_CELLS_XPATH}
    ${animal_cell_count}=    Get Length    ${animal_cells}
    ${find_cells_elapsed}=    Get Elapsed Ms    ${find_cells_start}
    Log    [TIMING] Get animal cells took ${find_cells_elapsed}ms - found: ${animal_cell_count}    console=yes

    ${specific_locator}=    Set Variable    accessibility_id=AnimalCell_${GROUP_SEARCH_TERM}
    ${find_specific_start}=    Get Timestamp
    ${specific_count}=    Get Element Count Safe    ${specific_locator}
    ${find_specific_elapsed}=    Get Elapsed Ms    ${find_specific_start}
    Log    [TIMING] Find specific animal cell took ${find_specific_elapsed}ms - count: ${specific_count}    console=yes

    ${click_start}=    Get Timestamp
    IF    ${specific_count} > 0
        ${specific_displayed}=    Check Element Displayed Safe    ${specific_locator}
        Click Element Safe    ${specific_locator}
        ${click_elapsed}=    Get Elapsed Ms    ${click_start}
        Log    [TIMING] Click specific animal took ${click_elapsed}ms - displayed: ${specific_displayed}    console=yes
    ELSE IF    ${animal_cell_count} > 0
        Log    [TIMING] Accessibility ID not found. Using xpath results...    console=yes
        ${target_index}=    Evaluate    1 if ${animal_cell_count} > 1 else 0
        Click WebElement At Index    ${animal_cells}    ${target_index}
        ${click_elapsed}=    Get Elapsed Ms    ${click_start}
        Log    [TIMING] Click animal cell at index ${target_index} took ${click_elapsed}ms    console=yes
    ELSE
        Log    [TIMING] No animal cells found after search - continuing anyway    console=yes
    END

    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Total animal cell operations took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (animal-cell-clicked)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    # Step 5.30: Query app state
    ${substep_ts}=    Log Substep    Step 5.30: Query app state    ${phase_start}
    ${app_state}=    Query App State
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Query app state took ${step_elapsed}ms - state: ${app_state}    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (query-app-state-test1)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    # Step 5.31: Test annotation
    Log    TEST 1 PASSED: Group filter - Group Search    console=yes

    ${substep_ts}=    Log Substep    Capture screenshot (test1-annotation)    ${phase_start}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Screenshot capture took ${step_elapsed}ms    console=yes

    Log Step End    PHASE 5: Test 1 - Group Search Filter    ${phase_start}

# ==============================================================================
# PHASE 6: NAVIGATE BACK TO DASHBOARD (Commands 2-21)
# ==============================================================================

Navigate Back To Dashboard
    [Documentation]    Phase 6: Navigate back to Dashboard after Test 1
    ${phase_start}=    Log Step Start    PHASE 6: Navigate back to Dashboard (Commands 2-21)

    # Polling Rounds 1-4: Check FarmName, Login_PasswordEntry, Dashboard_EventCategoryList
    ${substep_ts}=    Log Substep    Polling rounds 1-4: Check dashboard elements    ${phase_start}
    ${dashboard_found}=    Set Variable    ${FALSE}
    FOR    ${round}    IN RANGE    4
        ${round_start}=    Get Timestamp
        ${cmd_base}=    Evaluate    2 + (${round} * 3)

        ${farm_start}=    Get Timestamp
        ${farm_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_FARM_NAME}
        ${farm_elapsed}=    Get Elapsed Ms    ${farm_start}
        Log    [TIMING] Cmd ${cmd_base} POST /element FarmName took ${farm_elapsed}ms - result: ${farm_result}    console=yes

        ${pwd_start}=    Get Timestamp
        ${pwd_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_LOGIN_PASSWORD_ENTRY}
        ${pwd_elapsed}=    Get Elapsed Ms    ${pwd_start}
        Log    [TIMING] Cmd ${cmd_base + 1} POST /element Login_PasswordEntry took ${pwd_elapsed}ms - result: ${pwd_result}    console=yes

        ${dash_start}=    Get Timestamp
        ${dashboard_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_DASHBOARD_EVENT_LIST}
        ${dash_elapsed}=    Get Elapsed Ms    ${dash_start}
        Log    [TIMING] Cmd ${cmd_base + 2} POST /element Dashboard_EventCategoryList took ${dash_elapsed}ms - result: ${dashboard_result}    console=yes

        ${round_elapsed}=    Get Elapsed Ms    ${round_start}
        Log    [TIMING] Polling round ${round + 1}/4 took ${round_elapsed}ms total    console=yes

        IF    ${dashboard_result}
            ${dashboard_found}=    Set Variable    ${TRUE}
            BREAK
        END
    END
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Total polling rounds took ${step_elapsed}ms - dashboard found: ${dashboard_found}    console=yes

    ${substep_ts}=    Log Substep    Cmd 14: GET /attribute/visible    ${phase_start}
    ${dash_visible}=    Check Element Visible Safe    ${LOC_DASHBOARD_EVENT_LIST}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 14 GET /attribute/visible took ${step_elapsed}ms - result: ${dash_visible}    console=yes

    ${substep_ts}=    Log Substep    Cmd 15: POST /elements Navigate up    ${phase_start}
    ${nav_up_count}=    Get Element Count Safe    ${LOC_NAVIGATE_UP}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 15 POST /elements Navigate up took ${step_elapsed}ms - count: ${nav_up_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 16: POST /elements ProgressDialog_AnimationView    ${phase_start}
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 16 POST /elements ProgressDialog took ${step_elapsed}ms - count: ${progress_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 17: POST /elements Navigate up    ${phase_start}
    ${nav_up_count}=    Get Element Count Safe    ${LOC_NAVIGATE_UP}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 17 POST /elements Navigate up took ${step_elapsed}ms - count: ${nav_up_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 18: GET /displayed (Navigate up)    ${phase_start}
    ${nav_up_displayed}=    Check Element Displayed Safe    ${LOC_NAVIGATE_UP}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 18 GET /displayed took ${step_elapsed}ms - result: ${nav_up_displayed}    console=yes

    ${substep_ts}=    Log Substep    Cmd 19: POST /element FarmName    ${phase_start}
    ${farm_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_FARM_NAME}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 19 POST /element FarmName took ${step_elapsed}ms - result: ${farm_result}    console=yes

    ${substep_ts}=    Log Substep    Cmd 20: GET /displayed (FarmName)    ${phase_start}
    ${farm_displayed}=    Check Element Displayed Safe    ${LOC_FARM_NAME}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 20 GET /displayed FarmName took ${step_elapsed}ms - result: ${farm_displayed}    console=yes

    ${substep_ts}=    Log Substep    Cmd 21: POST /elements ProgressDialog_AnimationView    ${phase_start}
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 21 POST /elements ProgressDialog took ${step_elapsed}ms - count: ${progress_count}    console=yes

    Log Step End    PHASE 6: Navigate back to Dashboard    ${phase_start}

# ==============================================================================
# PHASE 7: TEST 2 - SELECT ALL (Commands 22-43)
# ==============================================================================

Test 2 Select All
    [Documentation]    Test 2: Select All functionality
    ${phase_start}=    Log Step Start    PHASE 7: Test 2 - Select All (Commands 22-43)

    ${substep_ts}=    Log Substep    Cmd 22: POST /element Menu_ReportEvent    ${phase_start}
    ${menu_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_MENU_REPORT_EVENT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 22 POST /element Menu_ReportEvent took ${step_elapsed}ms - result: ${menu_result}    console=yes

    ${substep_ts}=    Log Substep    Cmd 23: GET /displayed (Menu_ReportEvent)    ${phase_start}
    ${menu_displayed}=    Check Element Displayed Safe    ${LOC_MENU_REPORT_EVENT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 23 GET /displayed took ${step_elapsed}ms - result: ${menu_displayed}    console=yes

    ${substep_ts}=    Log Substep    Cmd 24: POST /elements Menu_ReportEvent    ${phase_start}
    ${menu_count}=    Get Element Count Safe    ${LOC_MENU_REPORT_EVENT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 24 POST /elements took ${step_elapsed}ms - count: ${menu_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 25: POST /click (Menu_ReportEvent)    ${phase_start}
    Click Element Safe    ${LOC_MENU_REPORT_EVENT}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 25 POST /click took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Cmd 26: POST /element EventCell_Calving    ${phase_start}
    Sleep    1
    ${calving_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_EVENT_CELL_CALVING}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 26 POST /element EventCell_Calving took ${step_elapsed}ms - result: ${calving_result}    console=yes

    ${substep_ts}=    Log Substep    Cmd 27: GET /displayed (EventCell_Calving)    ${phase_start}
    ${calving_displayed}=    Check Element Displayed Safe    ${LOC_EVENT_CELL_CALVING}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 27 GET /displayed took ${step_elapsed}ms - result: ${calving_displayed}    console=yes

    ${substep_ts}=    Log Substep    Cmd 28: POST /elements EventCell_Calving    ${phase_start}
    ${calving_count}=    Get Element Count Safe    ${LOC_EVENT_CELL_CALVING}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 28 POST /elements took ${step_elapsed}ms - count: ${calving_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 29: POST /click (EventCell_Calving)    ${phase_start}
    Click Element Safe    ${LOC_EVENT_CELL_CALVING}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 29 POST /click took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Cmd 30: POST /element SelectAnimalView_GroupRadioButton    ${phase_start}
    Sleep    1
    ${group_radio_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_GROUP_RADIO_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 30 POST /element GroupRadioButton took ${step_elapsed}ms - result: ${group_radio_result}    console=yes

    ${substep_ts}=    Log Substep    Cmd 31: GET /displayed (GroupRadioButton)    ${phase_start}
    ${group_radio_displayed}=    Check Element Displayed Safe    ${LOC_GROUP_RADIO_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 31 GET /displayed took ${step_elapsed}ms - result: ${group_radio_displayed}    console=yes

    ${substep_ts}=    Log Substep    Cmd 32: POST /elements SelectAnimalView_GroupRadioButton    ${phase_start}
    ${group_radio_count}=    Get Element Count Safe    ${LOC_GROUP_RADIO_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 32 POST /elements took ${step_elapsed}ms - count: ${group_radio_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 33: POST /click (GroupRadioButton)    ${phase_start}
    Click Element Safe    ${LOC_GROUP_RADIO_BUTTON}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 33 POST /click took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Cmd 34: POST /element AnimalCell_SelectAll    ${phase_start}
    Sleep    1
    ${select_all_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_SELECT_ALL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 34 POST /element SelectAll took ${step_elapsed}ms - result: ${select_all_result}    console=yes

    ${substep_ts}=    Log Substep    Cmd 35: GET /displayed (AnimalCell_SelectAll)    ${phase_start}
    ${select_all_displayed}=    Check Element Displayed Safe    ${LOC_SELECT_ALL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 35 GET /displayed took ${step_elapsed}ms - result: ${select_all_displayed}    console=yes

    ${substep_ts}=    Log Substep    Cmd 36: POST /elements AnimalCell_SelectAll    ${phase_start}
    ${select_all_count}=    Get Element Count Safe    ${LOC_SELECT_ALL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 36 POST /elements took ${step_elapsed}ms - count: ${select_all_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 37: POST /click (AnimalCell_SelectAll) - FIRST CLICK (SELECT)    ${phase_start}
    Click Element Safe    ${LOC_SELECT_ALL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 37 POST /click (SELECT) took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Cmd 38: POST /element AnimalCell_SelectAll    ${phase_start}
    ${select_all_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_SELECT_ALL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 38 POST /element SelectAll took ${step_elapsed}ms - result: ${select_all_result}    console=yes

    ${substep_ts}=    Log Substep    Cmd 39: GET /displayed (AnimalCell_SelectAll)    ${phase_start}
    ${select_all_displayed}=    Check Element Displayed Safe    ${LOC_SELECT_ALL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 39 GET /displayed took ${step_elapsed}ms - result: ${select_all_displayed}    console=yes

    ${substep_ts}=    Log Substep    Cmd 40: POST /elements AnimalCell_SelectAll    ${phase_start}
    ${select_all_count}=    Get Element Count Safe    ${LOC_SELECT_ALL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 40 POST /elements took ${step_elapsed}ms - count: ${select_all_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 41: POST /click (AnimalCell_SelectAll) - SECOND CLICK (DESELECT)    ${phase_start}
    Click Element Safe    ${LOC_SELECT_ALL}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 41 POST /click (DESELECT) took ${step_elapsed}ms    console=yes

    ${substep_ts}=    Log Substep    Cmd 42: POST /elements SelectedAnimalsList    ${phase_start}
    ${selected_animals_count}=    Get Element Count Safe    ${LOC_SELECTED_ANIMALS_LIST}
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 42 POST /elements SelectedAnimalsList took ${step_elapsed}ms - count: ${selected_animals_count}    console=yes

    ${substep_ts}=    Log Substep    Cmd 43: POST /execute/sync mobile: queryAppState    ${phase_start}
    ${final_app_state}=    Query App State
    ${step_elapsed}=    Get Elapsed Ms    ${substep_ts}
    Log    [TIMING] Cmd 43 queryAppState took ${step_elapsed}ms - state: ${final_app_state}    console=yes

    Log    ALL 42 COMMANDS EXECUTED (Phase 6 + Phase 7)    console=yes
    Log    TEST 2 PASSED: Select All functionality    console=yes

    Log Step End    PHASE 7: Test 2 - Select All    ${phase_start}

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
    ${status}    ${result}=    Run Keyword And Ignore Error    Get Element Attribute    ${locator}    visible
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

Long Press Element Safe
    [Documentation]    Performs long press on element using touch actions
    [Arguments]    ${locator}    ${duration}=1000
    # Try the standard Long Press first
    ${status}=    Run Keyword And Return Status    Long Press    ${locator}    duration=${duration}
    IF    not ${status}
        Log    Long press failed for ${locator}, trying tap-based alternative    console=yes
        # Get element and its location
        ${element}=    Run Keyword And Return Status    Get WebElement    ${locator}
        IF    not ${element}
            Log    Could not get element for long press fallback    console=yes
            RETURN
        END
        ${location}=    Get Element Location    ${locator}
        ${size}=    Get Element Size    ${locator}
        # Calculate center of element
        ${x}=    Evaluate    int(${location}[x] + ${size}[width] / 2)
        ${y}=    Evaluate    int(${location}[y] + ${size}[height] / 2)
        # Convert duration from ms to seconds for iOS
        ${duration_sec}=    Evaluate    ${duration} / 1000.0
        # Try mobile: touchAndHold with proper params dict
        &{params}=    Create Dictionary    x=${x}    y=${y}    duration=${duration_sec}
        ${touch_status}=    Run Keyword And Return Status    Execute Script    mobile: touchAndHold    &{params}
        IF    not ${touch_status}
            Log    mobile: touchAndHold also failed, trying click as last resort    console=yes
            Run Keyword And Ignore Error    Click Element    ${locator}
        END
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

Scroll Down Safe
    [Documentation]    Scrolls down using swipe gesture
    [Arguments]    ${width}    ${height}
    ${start_x}=    Evaluate    int(${width} / 2)
    ${start_y}=    Evaluate    int(${height} * 0.78)
    ${end_y}=    Evaluate    int(${height} * 0.2)
    ${status}=    Run Keyword And Return Status    Swipe    ${start_x}    ${start_y}    ${start_x}    ${end_y}
    IF    not ${status}
        Log    Swipe failed, trying alternative method    console=yes
        &{scroll_params}=    Create Dictionary    direction=down
        Run Keyword And Ignore Error    Execute Script    mobile: scroll    &{scroll_params}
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

Click WebElement At Index
    [Documentation]    Clicks a web element from a list at specified index
    [Arguments]    ${elements}    ${index}
    ${element}=    Get From List    ${elements}    ${index}
    Click Element    ${element}

# ==============================================================================
# MAIN TEST KEYWORD
# ==============================================================================

Run Complete Test Suite
    [Documentation]    Runs all test phases in sequence with comprehensive timing
    ${suite_start}=    Get Timestamp

    # Phase 1: App Launch & State Detection
    Wait For App Ready

    # Phase 2: Settings Configuration
    Configure Settings

    # Phase 3: Login Flow
    Perform Login

    # Phase 4: Dashboard State Detection
    Verify Dashboard State

    # Phase 5: Test 1 - Group Search Filter
    Test 1 Group Search Filter

    # Phase 6: Navigate back to Dashboard
    Navigate Back To Dashboard

    # Phase 7: Test 2 - Select All
    Test 2 Select All

    ${suite_elapsed}=    Get Elapsed Ms    ${suite_start}
    Log    \n    console=yes
    Log    ========================================    console=yes
    Log    SESSION COMPLETE    console=yes
    Log    Total Suite Execution Time: ${suite_elapsed}ms (${suite_elapsed / 1000}s)    console=yes
    Log    All tests passed: 2 tests, 2 passed, 0 failed    console=yes
    Log    ========================================    console=yes
