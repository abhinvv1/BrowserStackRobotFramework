*** Settings ***
Documentation    LambdaTest Diagnostic Test - Captures page source and screenshots to debug app state
Library     AppiumLibrary
Library     Collections
Library     String
Library     OperatingSystem
Library     DateTime
Resource    ../common/LTVariables.robot

Test Teardown    Safe Close App

*** Variables ***
${DIAGNOSTIC_OUTPUT_DIR}    ${CURDIR}/../../../results/lt_diagnostic

*** Test Cases ***
LT Diagnostic Session
    [Documentation]    Opens app on LambdaTest, captures page source and screenshots for debugging
    [Tags]    diagnostic    debug    lambdatest

    # Create output directory
    Create Directory    ${DIAGNOSTIC_OUTPUT_DIR}

    Log    ========== STARTING DIAGNOSTIC SESSION ==========    console=yes
    Log    Connecting to LambdaTest...    console=yes

    # Open app with minimal options
    Open LT App For Diagnosis

    Log    ========== APP OPENED - WAITING 5 SECONDS ==========    console=yes
    Sleep    5s    Waiting for app to fully load

    # Capture initial state
    Log    ========== CAPTURING INITIAL STATE ==========    console=yes
    Capture Diagnostic Info    step1_initial

    # Try to accept any alerts
    Log    ========== TRYING TO HANDLE ALERTS ==========    console=yes
    Try Accept Alert
    Sleep    2s
    Capture Diagnostic Info    step2_after_alert_attempt

    # Try different permission button locators
    Log    ========== TRYING PERMISSION BUTTONS ==========    console=yes
    Try Click Permission Buttons
    Sleep    2s
    Capture Diagnostic Info    step3_after_permission_attempt

    # Wait more and capture again
    Log    ========== WAITING 10 MORE SECONDS ==========    console=yes
    Sleep    10s
    Capture Diagnostic Info    step4_after_wait

    # Get device info
    Log    ========== GETTING DEVICE INFO ==========    console=yes
    ${device_info}=    Run Keyword And Ignore Error    Execute Script    mobile: deviceInfo
    Log    Device Info: ${device_info}    console=yes

    # Get contexts
    Log    ========== GETTING CONTEXTS ==========    console=yes
    ${contexts}=    Run Keyword And Ignore Error    Get Contexts
    Log    Contexts: ${contexts}    console=yes

    # Check for specific elements
    Log    ========== CHECKING FOR ELEMENTS ==========    console=yes
    Check Element Existence    id=com.mnt.espressotesting:id/longitude
    Check Element Existence    id=com.mnt.espressotesting:id/url
    Check Element Existence    id=com.mnt.espressotesting:id/go
    Check Element Existence    -android uiautomator=new UiSelector().text("While using the app")
    Check Element Existence    -android uiautomator=new UiSelector().text("Allow")
    Check Element Existence    -android uiautomator=new UiSelector().text("ALLOW")
    Check Element Existence    -android uiautomator=new UiSelector().text("OK")
    Check Element Existence    -android uiautomator=new UiSelector().textContains("permission")
    Check Element Existence    -android uiautomator=new UiSelector().textContains("location")

    Log    ========== DIAGNOSTIC SESSION COMPLETE ==========    console=yes
    Log    Check output files in: ${DIAGNOSTIC_OUTPUT_DIR}    console=yes

*** Keywords ***
Open LT App For Diagnosis
    [Documentation]    Opens app with diagnostic-friendly settings
    ${lt_options}=    Create Dictionary
    ...    w3c=${TRUE}
    ...    platformName=${PLATFORM_NAME}
    ...    deviceName=${DEVICE_NAME}
    ...    platformVersion=${PLATFORM_VERSION}
    ...    app=${LT_APP_URL}
    ...    isRealMobile=${TRUE}
    ...    build=Diagnostic Build
    ...    name=Diagnostic Session
    ...    project=Robot Framework LT Diagnostic
    ...    devicelog=${TRUE}
    ...    network=${TRUE}
    ...    video=${TRUE}
    ...    visual=${TRUE}
    ...    console=${TRUE}

    Log    Opening app with URL: ${LT_REMOTE_URL}    console=yes
    Log    App: ${LT_APP_URL}    console=yes
    Log    Device: ${DEVICE_NAME} Android ${PLATFORM_VERSION}    console=yes

    Open Application    ${LT_REMOTE_URL}
    ...    platformName=${PLATFORM_NAME}
    ...    appium:deviceName=${DEVICE_NAME}
    ...    appium:platformVersion=${PLATFORM_VERSION}
    ...    appium:app=${LT_APP_URL}
    ...    appium:automationName=${AUTOMATION_NAME}
    ...    appium:autoGrantPermissions=${TRUE}
    ...    appium:autoAcceptAlerts=${TRUE}
    ...    appium:newCommandTimeout=300
    ...    lt:options=${lt_options}

    Set Appium Timeout    30
    Log    App opened successfully    console=yes

Capture Diagnostic Info
    [Documentation]    Captures page source and screenshot
    [Arguments]    ${step_name}

    ${timestamp}=    Get Current Date    result_format=%Y%m%d_%H%M%S

    # Capture screenshot
    ${screenshot_path}=    Set Variable    ${DIAGNOSTIC_OUTPUT_DIR}/${step_name}_${timestamp}.png
    ${status}=    Run Keyword And Return Status    Capture Page Screenshot    ${screenshot_path}
    IF    ${status}
        Log    Screenshot saved: ${screenshot_path}    console=yes
    ELSE
        Log    Screenshot capture failed    console=yes
    END

    # Get and save page source
    ${page_source}=    Run Keyword And Ignore Error    Get Source
    ${source_status}=    Set Variable    ${page_source}[0]
    ${source_content}=    Set Variable    ${page_source}[1]

    IF    '${source_status}' == 'PASS'
        ${source_path}=    Set Variable    ${DIAGNOSTIC_OUTPUT_DIR}/${step_name}_${timestamp}_source.xml
        Create File    ${source_path}    ${source_content}
        Log    Page source saved: ${source_path}    console=yes

        # Log first 5000 chars of page source to console
        ${source_length}=    Get Length    ${source_content}
        Log    Page source length: ${source_length} chars    console=yes
        ${preview_length}=    Evaluate    min(5000, ${source_length})
        ${source_preview}=    Get Substring    ${source_content}    0    ${preview_length}
        Log    \n========== PAGE SOURCE PREVIEW ==========    console=yes
        Log    ${source_preview}    console=yes
        Log    ========== END PREVIEW ==========    console=yes
    ELSE
        Log    Failed to get page source: ${source_content}    console=yes
    END

Try Accept Alert
    [Documentation]    Try various methods to accept alerts

    # Method 1: Standard alert accept
    Log    Trying: Handle Alert (accept)    console=yes
    ${status1}=    Run Keyword And Return Status    Handle Alert    accept
    Log    Handle Alert result: ${status1}    console=yes

    # Method 2: Dismiss alert
    Log    Trying: Handle Alert (dismiss)    console=yes
    ${status2}=    Run Keyword And Return Status    Handle Alert    dismiss
    Log    Handle Alert dismiss result: ${status2}    console=yes

    # Method 3: Mobile acceptAlert
    Log    Trying: mobile: acceptAlert    console=yes
    ${status3}=    Run Keyword And Return Status    Execute Script    mobile: acceptAlert
    Log    mobile: acceptAlert result: ${status3}    console=yes

Try Click Permission Buttons
    [Documentation]    Try clicking various permission button patterns

    @{permission_locators}=    Create List
    ...    -android uiautomator=new UiSelector().text("While using the app")
    ...    -android uiautomator=new UiSelector().text("Allow")
    ...    -android uiautomator=new UiSelector().text("ALLOW")
    ...    -android uiautomator=new UiSelector().text("OK")
    ...    -android uiautomator=new UiSelector().text("Accept")
    ...    -android uiautomator=new UiSelector().text("ACCEPT")
    ...    -android uiautomator=new UiSelector().text("Continue")
    ...    -android uiautomator=new UiSelector().text("CONTINUE")
    ...    -android uiautomator=new UiSelector().resourceId("com.android.permissioncontroller:id/permission_allow_foreground_only_button")
    ...    -android uiautomator=new UiSelector().resourceId("com.android.permissioncontroller:id/permission_allow_button")
    ...    id=com.android.permissioncontroller:id/permission_allow_foreground_only_button
    ...    id=com.android.permissioncontroller:id/permission_allow_button

    FOR    ${locator}    IN    @{permission_locators}
        ${count}=    Run Keyword And Return Status    Get Element Count    ${locator}
        Log    Checking locator: ${locator} - found: ${count}    console=yes
        IF    ${count}
            ${click_status}=    Run Keyword And Return Status    Click Element    ${locator}
            Log    Clicked: ${locator} - result: ${click_status}    console=yes
            Sleep    1s
        END
    END

Check Element Existence
    [Documentation]    Check if an element exists and log result
    [Arguments]    ${locator}

    ${status}    ${elements}=    Run Keyword And Ignore Error    Get WebElements    ${locator}
    IF    '${status}' == 'PASS'
        ${count}=    Get Length    ${elements}
        Log    Element check: ${locator} => FOUND ${count} elements    console=yes
    ELSE
        Log    Element check: ${locator} => NOT FOUND (${elements})    console=yes
    END

Safe Close App
    [Documentation]    Safely close the app
    Log    Closing app...    console=yes
    Run Keyword And Ignore Error    Close Application
    Log    App closed    console=yes
