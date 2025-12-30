*** Variables ***
# Local Appium Configuration
${REMOTE_URL}                   http://127.0.0.1:4723

# Device Configuration
${PLATFORM_NAME}                iOS
${PLATFORM_VERSION}             18.2
${DEVICE_NAME}                  iPhone 14 Pro
${DEVICE_UDID}                  00008110-001514300A46401E
${AUTOMATION_NAME}              XCUITest
${WDA_LOCAL_PORT}               8100
${WDA_URL}                      http://127.0.0.1:8100
${WAIT_FOR_QUIESCENCE}          false

# App Configuration
${BUNDLE_ID}                    com.SCR.F1.iOS
${BUNDLE_ID_FULL}               com.SCR.F1.iOS.6SB8765Z28

# Credentials
${USERNAME}                     sh_mobile_remote_ios@yopmail.com
${PASSWORD}                     SHauto12!
${FARM_ID}                      EU2860713
${GROUP_SEARCH_TERM}            Gr0vSAzmSE

# Timeouts
${IMPLICIT_WAIT}                10
${POLL_INTERVAL}                0.25
${MAX_POLL_COUNT}               24
${MAX_LOADING_CHECKS}           60
${LONG_PRESS_DURATION}          1000

# Locators - Login Screen
${LOC_LOGIN_LOGO}               accessibility_id=Login_LogoImage
${LOC_LOGIN_PASSWORD_ENTRY}     accessibility_id=Login_PasswordEntry
${LOC_LOGIN_USERNAME_ENTRY}     xpath=//*[@*='Login_UserNameEntry']
${LOC_LOGIN_FARM_ID_ENTRY}      xpath=//*[@*='Login_FarmIdEntry']
${LOC_LOGIN_APPLY_BUTTON}       accessibility_id=Login_ApplyButton

# Locators - Settings
${LOC_SETTINGS_MAIN_VIEW}       accessibility_id=SettingsView_MainView
${LOC_COMBOBOX_TEXT}            accessibility_id=ComboBoxView_Text
${LOC_COMBOBOX_DEV}             accessibility_id=ComboBoxCell_Dev
${LOC_SETTINGS_SAVE_BUTTON}     accessibility_id=SettingsView_SaveButton
${LOC_TABLE}                    xpath=//XCUIElementTypeTable

# Locators - Dashboard
${LOC_FARM_NAME}                accessibility_id=FarmName
${LOC_DASHBOARD_EVENT_LIST}     accessibility_id=Dashboard_EventCategoryList
${LOC_NAVIGATE_UP}              accessibility_id=Navigate up
${LOC_PROGRESS_DIALOG}          accessibility_id=ProgressDialog_AnimationView
${LOC_LOADING_ANIMATION}        accessibility_id=LaunchView_LoadingAnimationView

# Locators - Menu & Events
${LOC_MENU_REPORT_EVENT}        accessibility_id=Menu_ReportEvent
${LOC_EVENT_CELL_CALVING}       accessibility_id=EventCell_Calving

# Locators - Select Animal View
${LOC_GROUP_RADIO_BUTTON}       accessibility_id=SelectAnimalView_GroupRadioButton
${LOC_SEARCH_FIELD}             accessibility_id=SelectAnimalView_SearchField
${LOC_ANIMAL_CELLS_XPATH}       xpath=//XCUIElementTypeCell[contains(@name,'AnimalCell_')]
${LOC_SELECT_ALL}               accessibility_id=AnimalCell_SelectAll
${LOC_SELECTED_ANIMALS_LIST}    id=SelectAnimalView_SelectedAnimalsList
