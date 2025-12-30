*** Variables ***
# ==============================================================================
# LAMBDATEST CONFIGURATION
# ==============================================================================
# Replace these with your actual LambdaTest credentials
${LT_USERNAME}                  
${LT_ACCESS_KEY}                
${LT_APP_URL}                   lt://APP1016054801766753306954275

# LambdaTest Remote URL
${LT_REMOTE_URL}                https://${LT_USERNAME}:${LT_ACCESS_KEY}@mobile-hub.lambdatest.com/wd/hub

# ==============================================================================
# DEVICE & PLATFORM CONFIGURATION
# ==============================================================================
${PLATFORM_NAME}                android
${PLATFORM_VERSION}             13
${DEVICE_NAME}                  Galaxy S23
${AUTOMATION_NAME}              UiAutomator2

# App Package for the test app (com.mnt.espressotesting)
${APP_PACKAGE}                  com.mnt.espressotesting
${APP_ACTIVITY}                 com.mnt.espressotesting.MainActivity

# ==============================================================================
# LAMBDATEST OPTIONS
# ==============================================================================
${PROJECT_NAME}                 Robot Framework LT Android Tests
${BUILD_NAME}                   LT Android Build
${SESSION_NAME}                 Robot Framework Android Test
${LT_DEVICE_LOG}                ${TRUE}
${LT_NETWORK_LOG}               ${TRUE}
${LT_VIDEO}                     ${TRUE}
${LT_VISUAL}                    ${TRUE}
${LT_CONSOLE}                   ${TRUE}

# ==============================================================================
# TEST CONFIGURATION
# ==============================================================================
${IMPLICIT_WAIT}                10
${TEST_URL}                     http://www.columbia.edu/~fdc/sample.html
${NUM_ITERATIONS}               1

# ==============================================================================
# ELEMENT LOCATORS
# ==============================================================================
# Permission dialog
${LOC_PERMISSION_ALLOW}         -android uiautomator=new UiSelector().text("While using the app")

# Main app elements
${LOC_LONGITUDE}                id=com.mnt.espressotesting:id/longitude
${LOC_URL_FIELD}                id=com.mnt.espressotesting:id/url
${LOC_GO_BUTTON}                id=com.mnt.espressotesting:id/go

# ==============================================================================
# TIMING CONFIGURATION
# ==============================================================================
${POLL_INTERVAL}                1
${MAX_POLL_COUNT}               30
${LONG_PRESS_DURATION}          300
