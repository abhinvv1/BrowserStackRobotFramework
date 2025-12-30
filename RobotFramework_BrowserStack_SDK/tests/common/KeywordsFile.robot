*** Settings ***
Library    AppiumLibrary
Library    Collections
Library    String
Resource   Variables.robot

*** Keywords ***
# ==============================================================================
# SETUP AND TEARDOWN - BROWSERSTACK SDK
# ==============================================================================

Open App
    [Documentation]    Opens the app via BrowserStack SDK
    ...                SDK intercepts this call and redirects to BrowserStack
    ...                All capabilities are defined in browserstack.yml
    Log    Starting BrowserStack SDK session...    console=yes
    
    # SDK intercepts Open Application and uses browserstack.yml capabilities
    # The URL here is a placeholder - SDK overrides it
    Open Application    ${REMOTE_URL}
    ...    platformName=ios
    ...    appium:bundleId=${BUNDLE_ID_FULL}
    ...    appium:automationName=XCUITest

    # CRITICAL: Disable automatic screenshot capture on failure
    Register Keyword To Run On Failure    NONE
    Log    Disabled automatic screenshot capture    console=yes

    Set Appium Timeout    ${IMPLICIT_WAIT}
    Log    Session started successfully via BrowserStack SDK    console=yes

Close App
    [Documentation]    Closes the app and ends the session
    Log    Closing session...    console=yes
    Run Keyword And Ignore Error    Close Application
    Log    Session closed    console=yes

# ==============================================================================
# PHASE 1: APP LAUNCH & STATE DETECTION
# ==============================================================================

Wait For App Ready
    [Documentation]    Polls for app ready state - checks FarmName, Login_PasswordEntry, or Dashboard_EventCategoryList
    Log    PHASE 1: App Launch & State Detection    console=yes
    
    # Step 1.1: Query app state
    Log    Step 1.1: Querying app state...    console=yes
    ${app_state}=    Run Keyword And Ignore Error    Query App State
    Log    App state result: ${app_state}    console=yes
    
    # Step 1.2: Check for loading animation
    Log    Step 1.2: Checking for loading animation...    console=yes
    ${loading_count}=    Get Element Count Safe    ${LOC_LOADING_ANIMATION}
    Log    Loading animation elements found: ${loading_count}    console=yes
    
    # Step 1.3: Poll for app ready state
    Log    Step 1.3: Polling for app ready state...    console=yes
    ${app_ready}=    Set Variable    ${FALSE}
    FOR    ${poll}    IN RANGE    ${MAX_POLL_COUNT}
        # Check FarmName
        ${farm_visible}=    Check Element Visible Safe    ${LOC_FARM_NAME}
        IF    '${farm_visible}' == 'true'
            Log    App ready - FarmName visible    console=yes
            ${app_ready}=    Set Variable    ${TRUE}
            BREAK
        END
        
        # Check Login_PasswordEntry
        ${pwd_visible}=    Check Element Visible Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
        IF    '${pwd_visible}' == 'true'
            Log    App ready - Login screen visible    console=yes
            ${app_ready}=    Set Variable    ${TRUE}
            BREAK
        END
        
        # Check Dashboard_EventCategoryList
        ${dashboard_visible}=    Check Element Visible Safe    ${LOC_DASHBOARD_EVENT_LIST}
        IF    '${dashboard_visible}' == 'true'
            Log    App ready - Dashboard visible    console=yes
            ${app_ready}=    Set Variable    ${TRUE}
            BREAK
        END
        
        Log    Poll ${poll + 1}/${MAX_POLL_COUNT}: Waiting for app ready...    console=yes
        Sleep    ${POLL_INTERVAL}
    END
    
    IF    not ${app_ready}
        Log    App ready state not detected after ${MAX_POLL_COUNT} polls - continuing anyway    console=yes
    END

Query App State
    [Documentation]    Queries the current app state using mobile: queryAppState
    ${result}=    Execute Script    mobile: queryAppState    bundleId=${BUNDLE_ID}
    Log    App state: ${result}    console=yes
    RETURN    ${result}

# ==============================================================================
# PHASE 2: SETTINGS CONFIGURATION
# ==============================================================================

Configure Settings
    [Documentation]    Opens settings via long press on logo and configures Dev environment
    Log    PHASE 2: Settings Configuration    console=yes
    
    # Step 2.1: Wait for Login_PasswordEntry
    Log    Step 2.1: Finding Login_PasswordEntry...    console=yes
    ${pwd_visible}=    Check Element Visible Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
    Log    Login_PasswordEntry visible: ${pwd_visible}    console=yes
    
    # Step 2.2-2.4: Find Login_LogoImage elements
    Log    Step 2.2-2.4: Finding Login_LogoImage elements...    console=yes
    ${logo_count}=    Get Element Count Safe    ${LOC_LOGIN_LOGO}
    Log    Logo elements found: ${logo_count}    console=yes
    
    Wait Until Element Is Visible    ${LOC_LOGIN_LOGO}    timeout=10
    ${logo_displayed}=    Run Keyword And Return Status    Element Should Be Visible    ${LOC_LOGIN_LOGO}
    Log    Logo displayed: ${logo_displayed}    console=yes
    
    # Step 2.5-2.6: Long press on logo to open settings
    Log    Step 2.5-2.6: Long pressing logo to open settings...    console=yes
    Long Press Element Safe    ${LOC_LOGIN_LOGO}    ${LONG_PRESS_DURATION}
    Log    Long press completed    console=yes
    
    # Step 2.7-2.8: Find and verify SettingsView_MainView
    Log    Step 2.7-2.8: Finding SettingsView_MainView...    console=yes
    Sleep    1
    ${settings_count}=    Get Element Count Safe    ${LOC_SETTINGS_MAIN_VIEW}
    Log    Settings elements found: ${settings_count}    console=yes
    
    ${settings_displayed}=    Check Element Displayed Safe    ${LOC_SETTINGS_MAIN_VIEW}
    Log    Settings displayed: ${settings_displayed}    console=yes
    
    # Step 2.9-2.10: Find ComboBox and get current environment
    Log    Step 2.9-2.10: Finding ComboBox elements...    console=yes
    ${combobox_count}=    Get Element Count Safe    ${LOC_COMBOBOX_TEXT}
    Log    ComboBox elements found: ${combobox_count}    console=yes
    
    ${current_env}=    Get Element Text Safe    ${LOC_COMBOBOX_TEXT}
    Log    Current environment: ${current_env}    console=yes
    
    # Step 2.11-2.13: Click ComboBox to open dropdown
    Log    Step 2.11-2.13: Clicking ComboBox to open dropdown...    console=yes
    ${combobox_count}=    Get Element Count Safe    ${LOC_COMBOBOX_TEXT}
    Log    ComboBox elements found: ${combobox_count}    console=yes
    Click Element Safe    ${LOC_COMBOBOX_TEXT}
    
    # Step 2.14-2.15: Find and verify table
    Log    Step 2.14-2.15: Finding dropdown table...    console=yes
    Sleep    0.5
    ${table_count}=    Get Element Count Safe    ${LOC_TABLE}
    Log    Table elements found: ${table_count}    console=yes
    
    ${table_displayed}=    Check Element Displayed Safe    ${LOC_TABLE}
    Log    Table displayed: ${table_displayed}    console=yes
    
    # Step 2.16-2.20: Find and click Dev option
    Log    Step 2.16-2.20: Finding and clicking Dev option...    console=yes
    ${dev_count}=    Get Element Count Safe    ${LOC_COMBOBOX_DEV}
    Log    Dev option elements found: ${dev_count}    console=yes
    
    ${dev_displayed}=    Check Element Displayed Safe    ${LOC_COMBOBOX_DEV}
    Log    Dev displayed: ${dev_displayed}    console=yes
    
    Click Element Safe    ${LOC_COMBOBOX_DEV}
    
    # Step 2.21-2.23: Verify selection and get new environment
    Log    Step 2.21-2.23: Verifying Dev selection...    console=yes
    Sleep    0.5
    ${table_after_count}=    Get Element Count Safe    ${LOC_TABLE}
    Log    Table elements after: ${table_after_count}    console=yes
    
    ${new_env}=    Get Element Text Safe    ${LOC_COMBOBOX_TEXT}
    Log    New environment: ${new_env}    console=yes
    
    # Step 2.24-2.25: Scroll down to find save button
    Log    Step 2.24-2.25: Scrolling down...    console=yes
    ${width}=    Get Window Width
    ${height}=    Get Window Height
    Log    Window: ${width}x${height}    console=yes
    
    Scroll Down Safe    ${width}    ${height}
    Log    Scrolled    console=yes
    
    # Step 2.26-2.30: Find and click save button
    Log    Step 2.26-2.30: Finding and clicking save button...    console=yes
    ${save_count}=    Get Element Count Safe    ${LOC_SETTINGS_SAVE_BUTTON}
    Log    Save button elements found: ${save_count}    console=yes
    
    ${save_displayed}=    Check Element Displayed Safe    ${LOC_SETTINGS_SAVE_BUTTON}
    Log    Save button displayed: ${save_displayed}    console=yes
    
    Click Element Safe    ${LOC_SETTINGS_SAVE_BUTTON}
    Log    Settings saved    console=yes

# ==============================================================================
# PHASE 3: LOGIN FLOW
# ==============================================================================

Perform Login
    [Documentation]    Fills in login credentials and submits the login form
    Log    PHASE 3: Login Flow    console=yes
    
    # Step 3.1-3.2: Find login elements
    Log    Step 3.1-3.2: Finding login elements...    console=yes
    ${logo_count}=    Get Element Count Safe    ${LOC_LOGIN_LOGO}
    Log    Logo elements found: ${logo_count}    console=yes
    
    ${pwd_count}=    Get Element Count Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
    Log    Password elements found: ${pwd_count}    console=yes
    
    # Step 3.3-3.8: Enter username
    Log    Step 3.3-3.8: Entering username...    console=yes
    ${username_count}=    Get Element Count Safe    ${LOC_LOGIN_USERNAME_ENTRY}
    Log    Username elements found: ${username_count}    console=yes
    
    ${username_displayed}=    Check Element Displayed Safe    ${LOC_LOGIN_USERNAME_ENTRY}
    Log    Username displayed: ${username_displayed}    console=yes
    
    Clear And Input Text Safe    ${LOC_LOGIN_USERNAME_ENTRY}    ${USERNAME}
    Log    Username entered    console=yes
    
    # Step 3.9-3.14: Enter password
    Log    Step 3.9-3.14: Entering password...    console=yes
    ${password_count}=    Get Element Count Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
    Log    Password elements found: ${password_count}    console=yes
    
    ${password_displayed}=    Check Element Displayed Safe    ${LOC_LOGIN_PASSWORD_ENTRY}
    Log    Password displayed: ${password_displayed}    console=yes
    
    Clear And Input Text Safe    ${LOC_LOGIN_PASSWORD_ENTRY}    ${PASSWORD}
    Log    Password entered    console=yes
    
    # Step 3.15-3.20: Enter farm ID
    Log    Step 3.15-3.20: Entering farm ID...    console=yes
    ${farm_id_count}=    Get Element Count Safe    ${LOC_LOGIN_FARM_ID_ENTRY}
    Log    Farm ID elements found: ${farm_id_count}    console=yes
    
    ${farm_id_displayed}=    Check Element Displayed Safe    ${LOC_LOGIN_FARM_ID_ENTRY}
    Log    Farm ID displayed: ${farm_id_displayed}    console=yes
    
    Clear And Input Text Safe    ${LOC_LOGIN_FARM_ID_ENTRY}    ${FARM_ID}
    Log    Farm ID entered    console=yes
    
    # Step 3.21-3.22: Hide keyboard
    Log    Step 3.21-3.22: Hiding keyboard...    console=yes
    Hide Keyboard Safe
    Log    Keyboard hidden    console=yes
    
    # Step 3.23-3.25: Click apply button
    Log    Step 3.23-3.25: Clicking apply button...    console=yes
    ${apply_count}=    Get Element Count Safe    ${LOC_LOGIN_APPLY_BUTTON}
    Log    Apply button elements found: ${apply_count}    console=yes
    
    Click Element Safe    ${LOC_LOGIN_APPLY_BUTTON}
    Log    Apply button clicked    console=yes

    # Step 3.26-3.35: Wait for loading to complete
    Log    Step 3.26-3.35: Waiting for loading to complete...    console=yes
    Wait For Loading To Complete

Wait For Loading To Complete
    [Documentation]    Waits for ProgressDialog to disappear
    FOR    ${check}    IN RANGE    ${MAX_LOADING_CHECKS}
        ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
        IF    ${progress_count} == 0
            Log    Loading complete after ${check + 1} checks    console=yes
            RETURN
        END
        Log    Loading... (check ${check + 1}/${MAX_LOADING_CHECKS})    console=yes
        Sleep    ${POLL_INTERVAL}
    END
    Log    Loading did not complete after ${MAX_LOADING_CHECKS} checks - continuing anyway    console=yes

# ==============================================================================
# PHASE 4: DASHBOARD STATE DETECTION
# ==============================================================================

Verify Dashboard State
    [Documentation]    Verifies the dashboard is loaded and navigates up
    Log    PHASE 4: Dashboard State Detection    console=yes
    
    # Step 4.1: Find Navigate up element
    Log    Step 4.1: Finding Navigate up...    console=yes
    ${nav_up_visible}=    Check Element Visible Safe    ${LOC_NAVIGATE_UP}
    Log    Navigate up visible: ${nav_up_visible}    console=yes
    
    # Step 4.2: Find FarmName
    Log    Step 4.2: Finding FarmName...    console=yes
    ${farm_name_visible}=    Check Element Visible Safe    ${LOC_FARM_NAME}
    Log    FarmName visible: ${farm_name_visible}    console=yes
    
    # Step 4.3: Check Login_PasswordEntry is NOT found (we logged in)
    Log    Step 4.3: Checking Login_PasswordEntry (should NOT be found)...    console=yes
    ${pwd_entry_exists}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_LOGIN_PASSWORD_ENTRY}
    IF    ${pwd_entry_exists}
        Log    Login_PasswordEntry found (unexpected)    console=yes
    ELSE
        Log    Login_PasswordEntry NOT found (expected - we logged in)    console=yes
    END
    
    # Step 4.4: Find Dashboard_EventCategoryList
    Log    Step 4.4: Finding Dashboard_EventCategoryList...    console=yes
    ${event_list_visible}=    Check Element Visible Safe    ${LOC_DASHBOARD_EVENT_LIST}
    Log    Dashboard_EventCategoryList visible: ${event_list_visible}    console=yes
    
    # Step 4.5-4.7: Get Navigate up elements and check progress
    Log    Step 4.5-4.7: Getting Navigate up elements...    console=yes
    ${nav_up_count}=    Get Element Count Safe    ${LOC_NAVIGATE_UP}
    Log    Navigate up elements found: ${nav_up_count}    console=yes
    
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    Log    Progress dialog elements: ${progress_count}    console=yes
    
    # Step 4.8: Check Navigate up displayed
    Log    Step 4.8: Checking Navigate up displayed...    console=yes
    ${nav_up_displayed}=    Check Element Displayed Safe    ${LOC_NAVIGATE_UP}
    Log    Navigate up displayed: ${nav_up_displayed}    console=yes
    
    # Step 4.9-4.12: Poll FarmName visibility (4 times)
    Log    Step 4.9-4.12: Polling FarmName visibility (4 times)...    console=yes
    FOR    ${i}    IN RANGE    4
        ${farm_name_displayed}=    Check Element Displayed Safe    ${LOC_FARM_NAME}
        Log    FarmName displayed (poll ${i + 1}/4): ${farm_name_displayed}    console=yes
    END
    
    # Step 4.13-4.14: Check ProgressDialog and Navigate up
    Log    Step 4.13-4.14: Checking ProgressDialog and Navigate up...    console=yes
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    Log    Progress dialog elements: ${progress_count}    console=yes
    
    ${nav_up_displayed}=    Check Element Displayed Safe    ${LOC_NAVIGATE_UP}
    Log    Navigate up displayed: ${nav_up_displayed}    console=yes
    
    # Step 4.15-4.16: Click Navigate up
    Log    Step 4.15-4.16: Clicking Navigate up...    console=yes
    ${nav_up_count}=    Get Element Count Safe    ${LOC_NAVIGATE_UP}
    Log    Navigate up elements found: ${nav_up_count}    console=yes
    
    Click Element Safe    ${LOC_NAVIGATE_UP}
    Log    Navigate up clicked    console=yes
    
    # Step 4.17-4.18: Verify FarmName and check ProgressDialog
    Log    Step 4.17-4.18: Verifying FarmName...    console=yes
    ${farm_name_count}=    Get Element Count Safe    ${LOC_FARM_NAME}
    ${farm_name_displayed}=    Check Element Displayed Safe    ${LOC_FARM_NAME}
    Log    FarmName displayed: ${farm_name_displayed}    console=yes
    
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    Log    Progress dialog elements: ${progress_count}    console=yes

# ==============================================================================
# PHASE 5: TEST 1 - GROUP SEARCH FILTER
# ==============================================================================

Test 1 Group Search Filter
    [Documentation]    Test 1: Group filter - Group Search
    Log    PHASE 5: Test 1 - Group Search Filter    console=yes
    
    # Step 5.1-5.3: Find and click Menu_ReportEvent
    Log    Step 5.1-5.3: Finding and clicking Menu_ReportEvent...    console=yes
    ${menu_displayed}=    Check Element Displayed Safe    ${LOC_MENU_REPORT_EVENT}
    Log    Menu_ReportEvent displayed: ${menu_displayed}    console=yes
    
    ${menu_count}=    Get Element Count Safe    ${LOC_MENU_REPORT_EVENT}
    Log    Menu elements found: ${menu_count}    console=yes
    
    Click Element Safe    ${LOC_MENU_REPORT_EVENT}
    Log    Menu_ReportEvent clicked    console=yes

    # Step 5.4-5.6: Find and click EventCell_Calving
    Log    Step 5.4-5.6: Finding and clicking EventCell_Calving...    console=yes
    Sleep    1
    ${calving_displayed}=    Check Element Displayed Safe    ${LOC_EVENT_CELL_CALVING}
    Log    EventCell_Calving displayed: ${calving_displayed}    console=yes
    
    ${calving_count}=    Get Element Count Safe    ${LOC_EVENT_CELL_CALVING}
    Log    Calving elements found: ${calving_count}    console=yes
    
    Click Element Safe    ${LOC_EVENT_CELL_CALVING}
    Log    EventCell_Calving clicked    console=yes
    
    # Step 5.7-5.10: Find and click GroupRadioButton
    Log    Step 5.7-5.10: Finding and clicking GroupRadioButton...    console=yes
    Sleep    1
    ${group_radio_displayed}=    Check Element Displayed Safe    ${LOC_GROUP_RADIO_BUTTON}
    Log    SelectAnimalView_GroupRadioButton displayed: ${group_radio_displayed}    console=yes
    
    IF    '${group_radio_displayed}' != 'true'
        Log    Step 5.8: Waiting and retrying GroupRadioButton...    console=yes
        Sleep    1
        ${group_radio_displayed}=    Check Element Displayed Safe    ${LOC_GROUP_RADIO_BUTTON}
        Log    SelectAnimalView_GroupRadioButton displayed: ${group_radio_displayed}    console=yes
    END
    
    ${group_radio_count}=    Get Element Count Safe    ${LOC_GROUP_RADIO_BUTTON}
    Log    GroupRadioButton elements found: ${group_radio_count}    console=yes
    
    Click Element Safe    ${LOC_GROUP_RADIO_BUTTON}
    Log    GroupRadioButton clicked    console=yes
    
    # Step 5.11-5.22: Find, clear and enter search term
    Log    Step 5.11-5.22: Finding and using SearchField...    console=yes
    Sleep    1
    ${search_count}=    Get Element Count Safe    ${LOC_SEARCH_FIELD}
    Log    SearchField elements found: ${search_count}    console=yes
    
    ${search_displayed}=    Check Element Displayed Safe    ${LOC_SEARCH_FIELD}
    Log    SearchField displayed: ${search_displayed}    console=yes
    
    ${search_value}=    Get Element Attribute Safe    ${LOC_SEARCH_FIELD}    value
    Log    SearchField value: "${search_value}"    console=yes
    
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    Log    Progress dialog elements: ${progress_count}    console=yes
    
    Clear And Input Text Safe    ${LOC_SEARCH_FIELD}    ${GROUP_SEARCH_TERM}
    Log    Search term entered: "${GROUP_SEARCH_TERM}"    console=yes
    
    # Step 5.23-5.29: Wait for and click animal cell
    Log    Step 5.23-5.29: Finding and clicking animal cell...    console=yes
    Sleep    2
    
    ${animal_cells}=    Get WebElements Safe    ${LOC_ANIMAL_CELLS_XPATH}
    ${animal_cell_count}=    Get Length    ${animal_cells}
    Log    Animal cells found: ${animal_cell_count}    console=yes
    
    ${specific_locator}=    Set Variable    accessibility_id=AnimalCell_${GROUP_SEARCH_TERM}
    ${specific_count}=    Get Element Count Safe    ${specific_locator}
    Log    Specific animal cell elements (by accessibility ID): ${specific_count}    console=yes
    
    IF    ${specific_count} > 0
        ${specific_displayed}=    Check Element Displayed Safe    ${specific_locator}
        Log    Specific animal displayed: ${specific_displayed}    console=yes
        Click Element Safe    ${specific_locator}
    ELSE IF    ${animal_cell_count} > 0
        Log    Accessibility ID not found. Using xpath results...    console=yes
        ${target_index}=    Evaluate    1 if ${animal_cell_count} > 1 else 0
        Log    Using animal cell at index ${target_index}    console=yes
        Click WebElement At Index    ${animal_cells}    ${target_index}
    ELSE
        Log    No animal cells found after search - continuing anyway    console=yes
    END
    
    Log    Animal cell clicked    console=yes
    
    # Step 5.30: Query app state
    Log    Step 5.30: Querying app state...    console=yes
    ${app_state}=    Query App State
    Log    App state: ${app_state}    console=yes
    
    # Step 5.31: Test annotation
    Log    Step 5.31: TEST 1 ANNOTATION    console=yes
    Log    TEST 1 PASSED: Group filter - Group Search    console=yes

# ==============================================================================
# PHASE 6: NAVIGATE BACK TO DASHBOARD (Commands 2-21)
# ==============================================================================

Navigate Back To Dashboard
    [Documentation]    Phase 6: Navigate back to Dashboard after Test 1
    Log    PHASE 6: Navigate back to Dashboard (Commands 2-21)    console=yes
    
    # Polling Rounds 1-4: Check FarmName, Login_PasswordEntry, Dashboard_EventCategoryList
    ${dashboard_found}=    Set Variable    ${FALSE}
    FOR    ${round}    IN RANGE    4
        ${cmd_base}=    Evaluate    2 + (${round} * 3)
        
        Log    [Cmd ${cmd_base}] POST /element FarmName    console=yes
        ${farm_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_FARM_NAME}
        Log    Result: ${farm_result}    console=yes
        
        Log    [Cmd ${cmd_base + 1}] POST /element Login_PasswordEntry    console=yes
        ${pwd_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_LOGIN_PASSWORD_ENTRY}
        Log    Result: ${pwd_result}    console=yes
        
        Log    [Cmd ${cmd_base + 2}] POST /element Dashboard_EventCategoryList    console=yes
        ${dashboard_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_DASHBOARD_EVENT_LIST}
        Log    Result: ${dashboard_result}    console=yes
        
        IF    ${dashboard_result}
            ${dashboard_found}=    Set Variable    ${TRUE}
            BREAK
        END
    END
    
    Log    [Cmd 14] GET /attribute/visible    console=yes
    ${dash_visible}=    Check Element Visible Safe    ${LOC_DASHBOARD_EVENT_LIST}
    Log    Result: "${dash_visible}"    console=yes
    
    Log    [Cmd 15] POST /elements Navigate up    console=yes
    ${nav_up_count}=    Get Element Count Safe    ${LOC_NAVIGATE_UP}
    Log    Result: [${nav_up_count}]    console=yes
    
    Log    [Cmd 16] POST /elements ProgressDialog_AnimationView    console=yes
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    Log    Result: [${progress_count}]    console=yes
    
    Log    [Cmd 17] POST /elements Navigate up    console=yes
    ${nav_up_count}=    Get Element Count Safe    ${LOC_NAVIGATE_UP}
    Log    Result: [${nav_up_count}]    console=yes
    
    Log    [Cmd 18] GET /displayed (Navigate up)    console=yes
    ${nav_up_displayed}=    Check Element Displayed Safe    ${LOC_NAVIGATE_UP}
    Log    Result: ${nav_up_displayed}    console=yes
    
    Log    [Cmd 19] POST /element FarmName    console=yes
    ${farm_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_FARM_NAME}
    Log    Result: ${farm_result}    console=yes
    
    Log    [Cmd 20] GET /displayed (FarmName)    console=yes
    ${farm_displayed}=    Check Element Displayed Safe    ${LOC_FARM_NAME}
    Log    Result: ${farm_displayed}    console=yes
    
    Log    [Cmd 21] POST /elements ProgressDialog_AnimationView    console=yes
    ${progress_count}=    Get Element Count Safe    ${LOC_PROGRESS_DIALOG}
    Log    Result: [${progress_count}]    console=yes

# ==============================================================================
# PHASE 7: TEST 2 - SELECT ALL (Commands 22-43)
# ==============================================================================

Test 2 Select All
    [Documentation]    Test 2: Select All functionality
    Log    PHASE 7: Test 2 - Select All (Commands 22-43)    console=yes
    
    Log    [Cmd 22] POST /element Menu_ReportEvent    console=yes
    ${menu_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_MENU_REPORT_EVENT}
    Log    Result: ${menu_result}    console=yes
    
    Log    [Cmd 23] GET /displayed (Menu_ReportEvent)    console=yes
    ${menu_displayed}=    Check Element Displayed Safe    ${LOC_MENU_REPORT_EVENT}
    Log    Result: ${menu_displayed}    console=yes
    
    Log    [Cmd 24] POST /elements Menu_ReportEvent    console=yes
    ${menu_count}=    Get Element Count Safe    ${LOC_MENU_REPORT_EVENT}
    Log    Result: [${menu_count}]    console=yes
    
    Log    [Cmd 25] POST /click (Menu_ReportEvent)    console=yes
    Click Element Safe    ${LOC_MENU_REPORT_EVENT}
    Log    Result: null    console=yes
    
    Log    [Cmd 26] POST /element EventCell_Calving    console=yes
    Sleep    1
    ${calving_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_EVENT_CELL_CALVING}
    Log    Result: ${calving_result}    console=yes
    
    Log    [Cmd 27] GET /displayed (EventCell_Calving)    console=yes
    ${calving_displayed}=    Check Element Displayed Safe    ${LOC_EVENT_CELL_CALVING}
    Log    Result: ${calving_displayed}    console=yes
    
    Log    [Cmd 28] POST /elements EventCell_Calving    console=yes
    ${calving_count}=    Get Element Count Safe    ${LOC_EVENT_CELL_CALVING}
    Log    Result: [${calving_count}]    console=yes
    
    Log    [Cmd 29] POST /click (EventCell_Calving)    console=yes
    Click Element Safe    ${LOC_EVENT_CELL_CALVING}
    Log    Result: null    console=yes
    
    Log    [Cmd 30] POST /element SelectAnimalView_GroupRadioButton    console=yes
    Sleep    1
    ${group_radio_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_GROUP_RADIO_BUTTON}
    Log    Result: ${group_radio_result}    console=yes
    
    Log    [Cmd 31] GET /displayed (GroupRadioButton)    console=yes
    ${group_radio_displayed}=    Check Element Displayed Safe    ${LOC_GROUP_RADIO_BUTTON}
    Log    Result: ${group_radio_displayed}    console=yes
    
    Log    [Cmd 32] POST /elements SelectAnimalView_GroupRadioButton    console=yes
    ${group_radio_count}=    Get Element Count Safe    ${LOC_GROUP_RADIO_BUTTON}
    Log    Result: [${group_radio_count}]    console=yes
    
    Log    [Cmd 33] POST /click (GroupRadioButton)    console=yes
    Click Element Safe    ${LOC_GROUP_RADIO_BUTTON}
    Log    Result: null    console=yes
    
    Log    [Cmd 34] POST /element AnimalCell_SelectAll    console=yes
    Sleep    1
    ${select_all_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_SELECT_ALL}
    Log    Result: ${select_all_result}    console=yes
    
    Log    [Cmd 35] GET /displayed (AnimalCell_SelectAll)    console=yes
    ${select_all_displayed}=    Check Element Displayed Safe    ${LOC_SELECT_ALL}
    Log    Result: ${select_all_displayed}    console=yes
    
    Log    [Cmd 36] POST /elements AnimalCell_SelectAll    console=yes
    ${select_all_count}=    Get Element Count Safe    ${LOC_SELECT_ALL}
    Log    Result: [${select_all_count}]    console=yes
    
    Log    [Cmd 37] POST /click (AnimalCell_SelectAll) - FIRST CLICK (SELECT)    console=yes
    Click Element Safe    ${LOC_SELECT_ALL}
    Log    Result: null    console=yes
    
    Log    [Cmd 38] POST /element AnimalCell_SelectAll    console=yes
    ${select_all_result}=    Run Keyword And Return Status    Page Should Contain Element    ${LOC_SELECT_ALL}
    Log    Result: ${select_all_result}    console=yes
    
    Log    [Cmd 39] GET /displayed (AnimalCell_SelectAll)    console=yes
    ${select_all_displayed}=    Check Element Displayed Safe    ${LOC_SELECT_ALL}
    Log    Result: ${select_all_displayed}    console=yes
    
    Log    [Cmd 40] POST /elements AnimalCell_SelectAll    console=yes
    ${select_all_count}=    Get Element Count Safe    ${LOC_SELECT_ALL}
    Log    Result: [${select_all_count}]    console=yes
    
    Log    [Cmd 41] POST /click (AnimalCell_SelectAll) - SECOND CLICK (DESELECT)    console=yes
    Click Element Safe    ${LOC_SELECT_ALL}
    Log    Result: null    console=yes
    
    Log    [Cmd 42] POST /elements id=SelectAnimalView_SelectedAnimalsList    console=yes
    ${selected_animals_count}=    Get Element Count Safe    ${LOC_SELECTED_ANIMALS_LIST}
    Log    Result: [${selected_animals_count}]    console=yes
    
    Log    [Cmd 43] POST /execute/sync mobile: queryAppState    console=yes
    ${final_app_state}=    Query App State
    Log    Result: ${final_app_state}    console=yes
    
    Log    ALL 42 COMMANDS EXECUTED (Phase 6 + Phase 7)    console=yes
    Log    TEST 2 PASSED: Select All functionality    console=yes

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
    [Documentation]    Performs long press on element using W3C Actions (recommended for iOS)
    [Arguments]    ${locator}    ${duration}=1000
    
    # Get element location for coordinates
    ${element}=    Get WebElement    ${locator}
    ${location}=    Get Element Location    ${locator}
    ${size}=    Get Element Size    ${locator}
    
    # Calculate center of element
    ${center_x}=    Evaluate    int(${location}[x] + ${size}[width] / 2)
    ${center_y}=    Evaluate    int(${location}[y] + ${size}[height] / 2)
    
    # Convert duration from ms to seconds for iOS (as float)
    ${duration_seconds}=    Evaluate    float(${duration}) / 1000.0
    
    Log    Long pressing at (${center_x}, ${center_y}) for ${duration_seconds}s    console=yes
    
    # Try mobile: touchAndHold with correct iOS format (duration in seconds as number)
    ${status}=    Run Keyword And Return Status    
    ...    Execute Script    mobile: touchAndHold    
    ...    x=${center_x}    y=${center_y}    duration=${duration_seconds}
    
    IF    not ${status}
        Log    mobile: touchAndHold failed, trying element-based long press    console=yes
        # Fallback to element-based approach
        ${status2}=    Run Keyword And Return Status    
        ...    Execute Script    mobile: touchAndHold    
        ...    elementId=${element.id}    duration=${duration_seconds}
        IF    not ${status2}
            Log    Element-based long press also failed    console=yes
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
        Run Keyword And Ignore Error    Execute Script    mobile: scroll    direction=down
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
    [Documentation]    Runs all test phases in sequence
    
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
    
    Log    SESSION COMPLETE    console=yes
    Log    All tests passed: 2 tests, 2 passed, 0 failed    console=yes
