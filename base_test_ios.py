
def run_new_baseios_test(driver,provider,platform, no_of_itr_base_script):
    try:
        for i in range(no_of_itr_base_script):
            element = driver.find_element('xpath', '//XCUIElementTypeStaticText[@name="AWS Device Farm Sample app"]')

            for x in range(5):
                driver.find_element('xpath', '//XCUIElementTypeStaticText[@name="AWS Device Farm Sample app"]')
                is_displayed = element.is_displayed()
                is_enabled = element.is_enabled()
                elements = driver.find_elements('xpath', '//XCUIElementTypeButton')

            element.click()
            button = driver.find_element(By.ID, "HTTP")
            button.click()

            bar = driver.find_element(By.ID, "navigation bar")
            bar.send_keys("http://www.columbia.edu/~fdc/sample.html")
            page_source = driver.page_source

            driver.execute_script('mobile: pinch', {'scale': 0.5, 'velocity': -1})
            button = driver.find_element(By.ID, "Home")
            button.click()
            
            element = driver.find_element('xpath', '//XCUIElementTypeStaticText[@name="AWS Device Farm Sample app"]')
            element_text = element.text
            context = driver.contexts

            screenshot = driver.get_screenshot_as_base64()
            element.clear()
            driver.set_page_load_timeout(5000)
            attribute_value = element.get_attribute('name')
       
            actions = ActionChains(driver)
            touch_input = PointerInput(interaction.POINTER_TOUCH, 'touch')
            actions.w3c_actions = ActionBuilder(driver, mouse=touch_input)
            actions.w3c_actions.pointer_action.move_to(element)
            actions.w3c_actions.pointer_action.pointer_down()
            actions.w3c_actions.pointer_action.release()
            actions.perform()
            element_rect = element.rect
        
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

            driver.execute_script('mobile: swipe', {'direction': 'down'})
            driver.tap([(100, 200)])

            button = driver.find_element(By.ID, "HTTP")
            button.click()

            bar = driver.find_element(By.ID, "navigation bar")
            bar.send_keys("http://www.columbia.edu/~fdc/sample.html")
        
            go = driver.find_element(By.ID, "Go")
            go.click()

            contexts = driver.contexts
            webview = contexts[1]
            driver.switch_to.context(webview)
            page_source = driver.page_source

            if no_of_itr_base_script > 1:
                driver.switch_to.context("NATIVE_APP")
                driver.terminate_app("AWSDeviceFarmiOSReferenceApp.xcuitests")
                driver.activate_app("AWSDeviceFarmiOSReferenceApp.xcuitests")
    finally:
        pass
    return

