
def run_new_baseandroid_test(driver,provider,platform, no_of_itr_base_script):
    for i in range(no_of_itr_base_script):
        try:
            # Find element using different strategies
            if len(driver.find_elements('-android uiautomator','new UiSelector().text("While using the app")')) >= 1:
                driver.find_element('-android uiautomator','new UiSelector().text("While using the app")').click()

            element = driver.find_element('id','com.mnt.espressotesting:id/longitude')
            for x in range(10):
                driver.find_element('id','com.mnt.espressotesting:id/longitude')
                is_displayed = element.is_displayed()
                is_enabled = element.is_enabled()
                elements = driver.find_elements('id','com.mnt.espressotesting:id/url')

            element.click()
           
            ele = driver.find_element('id','com.mnt.espressotesting:id/url')
            ele.click()
            ele.send_keys("http://www.columbia.edu/~fdc/sample.html")
           
            driver.execute_script("mobile: deviceInfo")
            element = driver.find_element('id','com.mnt.espressotesting:id/url')
            element_text = element.text
            context = driver.contexts
            ele = driver.find_element('id',"com.mnt.espressotesting:id/go")
            is_enabled = ele.is_enabled()
            screenshot = driver.get_screenshot_as_base64()
            element = driver.find_element('id','com.mnt.espressotesting:id/url')
            element.clear()
            driver.implicitly_wait(10)
            attribute_value = element.get_attribute('name')
            actions = ActionChains(driver)
            touch_input = PointerInput(interaction.POINTER_TOUCH, 'touch')
            actions.w3c_actions = ActionBuilder(driver, mouse=touch_input)
            actions.w3c_actions.pointer_action.move_to(element)
            actions.w3c_actions.pointer_action.pointer_down()
            actions.w3c_actions.pointer_action.release()
            element_rect = element.rect
            page_source = driver.page_source
            actions = ActionChains(driver)
            actions.w3c_actions = ActionBuilder(driver, mouse=PointerInput(interaction.POINTER_TOUCH, 'touch'))
            x = 100
            y = 200
            actions.w3c_actions.pointer_action.move_to_location(x, y)
            actions.w3c_actions.pointer_action.pointer_down()
            actions.w3c_actions.pointer_action.pause(300 / 1000)
            actions.w3c_actions.pointer_action.release()
            actions.perform()
            window_rect = driver.get_window_rect()
            driver.tap([(100, 200)])
            page_source = driver.page_source
            if no_of_itr_base_script > 1:
                driver.switch_to.context("NATIVE_APP")
                driver.terminate_app("com.mnt.espressotesting")
                driver.activate_app("com.mnt.espressotesting")
                driver.orientation = 'portrait'
        finally:
            pass
    return

