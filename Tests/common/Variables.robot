*** Variables ***
${REMOTE_URL}                   https://:@hub.browserstack.com/wd/hub
${BROWSERSTACK_USERNAME}        
${BROWSERSTACK_ACCESS_KEY}      

${APP_URL}                      bs://f335ad0119adac5451656b5723d2103d3e9b53ce
${BUNDLE_ID}                    com.SCR.F1.iOS
${BUNDLE_ID_FULL}               com.SCR.F1.iOS.6SB8765Z28

${PLATFORM_NAME}                ios
${PLATFORM_VERSION}             17
${DEVICE_NAME}                  iPhone 15 Pro
${AUTOMATION_NAME}              XCUITest
${APPIUM_VERSION}               2.4.1

${USERNAME}                     sh_mobile_remote_ios@yopmail.com
${PASSWORD}                     SHauto12!
${FARM_ID}                      EU2860713
${GROUP_SEARCH_TERM}            Gr0vSAzmSE

${IMPLICIT_WAIT}                3
${POLL_INTERVAL}                1
${MAX_POLL_COUNT}               24
${MAX_LOADING_CHECKS}           60
${LONG_PRESS_DURATION}          1000
${WAIT_FOR_QUIESCENCE}          false

${LOC_LOGIN_LOGO}               accessibility_id=Login_LogoImage
${LOC_LOGIN_PASSWORD_ENTRY}     accessibility_id=Login_PasswordEntry
${LOC_LOGIN_USERNAME_ENTRY}     xpath=//*[@*='Login_UserNameEntry']
${LOC_LOGIN_FARM_ID_ENTRY}      xpath=//*[@*='Login_FarmIdEntry']
${LOC_LOGIN_APPLY_BUTTON}       accessibility_id=Login_ApplyButton

${LOC_SETTINGS_MAIN_VIEW}       accessibility_id=SettingsView_MainView
${LOC_COMBOBOX_TEXT}            accessibility_id=ComboBoxView_Text
${LOC_COMBOBOX_DEV}             accessibility_id=ComboBoxCell_Dev
${LOC_SETTINGS_SAVE_BUTTON}     accessibility_id=SettingsView_SaveButton
${LOC_TABLE}                    xpath=//XCUIElementTypeTable

${LOC_FARM_NAME}                accessibility_id=FarmName
${LOC_DASHBOARD_EVENT_LIST}     accessibility_id=Dashboard_EventCategoryList
${LOC_NAVIGATE_UP}              accessibility_id=Navigate up
${LOC_PROGRESS_DIALOG}          accessibility_id=ProgressDialog_AnimationView
${LOC_LOADING_ANIMATION}        accessibility_id=LaunchView_LoadingAnimationView

${LOC_MENU_REPORT_EVENT}        accessibility_id=Menu_ReportEvent
${LOC_EVENT_CELL_CALVING}       accessibility_id=EventCell_Calving

${LOC_GROUP_RADIO_BUTTON}       accessibility_id=SelectAnimalView_GroupRadioButton
${LOC_SEARCH_FIELD}             accessibility_id=SelectAnimalView_SearchField
${LOC_ANIMAL_CELLS_XPATH}       xpath=//XCUIElementTypeCell[contains(@name,'AnimalCell_')]
${LOC_SELECT_ALL}               accessibility_id=AnimalCell_SelectAll
${LOC_SELECTED_ANIMALS_LIST}    id=SelectAnimalView_SelectedAnimalsList
