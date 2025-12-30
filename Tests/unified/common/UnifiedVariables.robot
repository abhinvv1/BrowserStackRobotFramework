*** Variables ***
# ==============================================================================
# UNIFIED VARIABLES FILE - iOS Tests on BrowserStack, LambdaTest, and Local
# ==============================================================================
#
# Usage:
#   robot --variable PLATFORM:browserstack Tests/unified/ios/UnifiedTestiOS.robot
#   robot --variable PLATFORM:lambdatest Tests/unified/ios/UnifiedTestiOS.robot
#   robot --variable PLATFORM:local Tests/unified/ios/UnifiedTestiOS.robot
#
# Or set via environment variable:
#   export PLATFORM=browserstack && robot Tests/unified/ios/UnifiedTestiOS.robot
# ==============================================================================

# Platform selector - override via command line: --variable PLATFORM:lambdatest
${PLATFORM}                     browserstack    # Options: browserstack, lambdatest, local

# ==============================================================================
# BROWSERSTACK CONFIGURATION
# ==============================================================================
${BSTACK_USERNAME}              
${BSTACK_ACCESS_KEY}            
${BSTACK_REMOTE_URL}            https://${BSTACK_USERNAME}:${BSTACK_ACCESS_KEY}@hub.browserstack.com/wd/hub
${BSTACK_APP_URL}               bs://sample-ios-app    # Replace with your iOS app hash
${BSTACK_APPIUM_VERSION}        2.4.1

# ==============================================================================
# LAMBDATEST CONFIGURATION
# ==============================================================================
# To get iOS app ID:
# 1. Upload your .ipa file: curl -u "username:accesskey" -X POST "https://manual-api.lambdatest.com/app/upload/realDevice" -F "appFile=@/path/to/app.ipa"
# 2. Use the app_id from the response (format: lt://APP...)
${LT_USERNAME}                  
${LT_ACCESS_KEY}                
${LT_REMOTE_URL}                https://${LT_USERNAME}:${LT_ACCESS_KEY}@mobile-hub.lambdatest.com/wd/hub
${LT_APP_URL}                   lt://APP10160251251763367167796135    # REQUIRED: Replace with your iOS app hash from upload

# ==============================================================================
# LOCAL CONFIGURATION
# ==============================================================================
${LOCAL_REMOTE_URL}             http://127.0.0.1:4723
${LOCAL_DEVICE_UDID}            00008110-001514300A46401E
${LOCAL_WDA_PORT}               8100

# ==============================================================================
# iOS DEVICE CONFIGURATION (Common across platforms)
# ==============================================================================
${PLATFORM_NAME}                iOS
${PLATFORM_VERSION}             17
${DEVICE_NAME}                  iPhone 15 Pro
${AUTOMATION_NAME}              XCUITest
${BUNDLE_ID}                    AWSDeviceFarmiOSReferenceApp.xcuitests
${WAIT_FOR_QUIESCENCE}          false

# ==============================================================================
# TEST DATA
# ==============================================================================
${TEST_URL}                     http://www.columbia.edu/~fdc/sample.html
${PINCH_SCALE}                  0.5
${PINCH_VELOCITY}               -1
${LONG_PRESS_DURATION}          300

# ==============================================================================
# TIMEOUTS & POLLING
# ==============================================================================
${IMPLICIT_WAIT}                10
${PAGE_LOAD_TIMEOUT}            5000
${POLL_INTERVAL}                1
${MAX_POLL_COUNT}               24

# ==============================================================================
# iOS LOCATORS (Based on base_test_ios.py - AWS Device Farm Sample App)
# ==============================================================================
${LOC_APP_TITLE}                xpath=//XCUIElementTypeStaticText[@name="AWS Device Farm Sample app"]
${LOC_ALL_BUTTONS}              xpath=//XCUIElementTypeButton
${LOC_HTTP_BUTTON}              id=HTTP
${LOC_NAVIGATION_BAR}           id=navigation bar
${LOC_HOME_BUTTON}              id=Home
${LOC_GO_BUTTON}                id=Go

# ==============================================================================
# TIMING STORAGE (populated during test execution)
# ==============================================================================
@{TIMING_LOG}    # List to store all timing entries
${TEST_START_TIME}    ${EMPTY}
