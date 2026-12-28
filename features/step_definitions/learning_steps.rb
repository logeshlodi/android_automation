# frozen_string_literal: true

# Steps for features/learning. They talk to screen objects instead of raw locators,
# except where the point of the feature is the locator itself.

def home_screen
  AppiumAndroid::Screens::HomeScreen.new($driver)
end

# 01 Locator strategies
Then(/^I can find the (.+) by (id|accessibility id|xpath|uiautomator|class name) "(.*)"$/) do |element, strategy, value|
  found = find_elements(**AppiumAndroid::Locator.build(strategy, value))
  expect(found).not_to be_empty, "no #{element} found by #{strategy} #{value.inspect}"
end

# 02 Waits
Then('the result becomes {string} within {int} seconds') do |expected, seconds|
  home_screen.wait_for_result(expected, timeout: seconds)
end

Given('I have converted {string} in the Length converter') do |number|
  home_screen.enter(number)
end

When('I open {string} from the menu') do |item|
  @history = home_screen.open_menu.open(item)
end

When('I delete history entry {int}') do |position|
  @history.delete(position)
end

Then('history becomes empty within {int} seconds') do |seconds|
  Selenium::WebDriver::Wait.new(timeout: seconds, message: 'history still has entries').until { @history.empty? }
end

# 03 Screen objects
Given('the converter is open') do
  expect(home_screen).to be_loaded
end

Then('the converter shows {string} to {string}') do |from, to|
  expect([home_screen.left_unit, home_screen.right_unit]).to eq([from, to])
end

When('I switch the units') do
  home_screen.switch_units
end

When('I pick {string} as the from unit') do |unit|
  home_screen.select_left_unit(unit)
end

When('I pick {string} as the to unit') do |unit|
  home_screen.select_right_unit(unit)
end

When('I enter {string}') do |number|
  home_screen.enter(number)
end

When('I open the {string} converter') do |category|
  home_screen.open_menu.open(category)
end

Then('the result is {string}') do |expected|
  home_screen.wait_for_result(expected)
end

# 04 Data tables
Then('these Foot values convert to Centimeter:') do |table|
  table.hashes.each do |row|
    restart_with_clear_input
    expect(home_screen.enter(row['foot']).wait_for_result(row['centimeter']).result).to eq(row['centimeter'])
  end
end

# Clears the input by restarting the app activity; the keypad's clear key has no stable id.
def restart_with_clear_input
  $driver.driver.terminate_app(AppiumAndroid::AppiumConfig::APP_PACKAGE)
  $driver.driver.activate_app(AppiumAndroid::AppiumConfig::APP_PACKAGE)
  expect(home_screen).to be_loaded
end

# 05 Device actions
When('I rotate the device to {word}') do |orientation|
  $driver.driver.rotation = orientation.to_sym
end

When('I send the app to the background for {int} seconds') do |seconds|
  $driver.driver.background_app(seconds)
end

Then('the app is in the foreground') do
  state = $driver.driver.app_state(AppiumAndroid::AppiumConfig::APP_PACKAGE)
  expect(state).to eq(:running_in_foreground)
end

When('I press the Back button') do
  $driver.driver.back
end

# 06 App lifecycle and diagnostics
When('I terminate the app') do
  expect($driver.driver.terminate_app(AppiumAndroid::AppiumConfig::APP_PACKAGE)).to be(true)
end

Then('the app is not running') do
  state = $driver.driver.app_state(AppiumAndroid::AppiumConfig::APP_PACKAGE)
  expect(state).to eq(:not_running)
end

When('I activate the app') do
  $driver.driver.activate_app(AppiumAndroid::AppiumConfig::APP_PACKAGE)
end

Then('the device reports Android API level {int} or newer') do |level|
  # "mobile: deviceInfo" is a UiAutomator2 extension command: one call, many facts about the phone.
  info = $driver.driver.execute_script('mobile: deviceInfo')
  expect(Integer(info['apiVersion'])).to be >= level
  log("Device: #{info['manufacturer']} #{info['model']}, Android #{info['platformVersion']} (API #{info['apiVersion']})")
end

Then('the device reports a screen size') do
  size = $driver.driver.window_size
  expect([size.width, size.height]).to all(be_positive)
end

When('I open the notification shade') do
  $driver.driver.open_notifications
  sleep 1 # the shade animates in; a fixed pause is fine here because nothing is read from it
end

When('I save a screenshot and the page source') do
  FileUtils.mkdir_p(SCREENSHOT_DIR)
  @screenshot = File.join(SCREENSHOT_DIR, 'evidence.png')
  $driver.screenshot(@screenshot)
  @source = $driver.get_source
  attach(@screenshot, 'image/png')
end

Then('the screenshot is a PNG image') do
  expect(File.binread(@screenshot, 8)).to eq("\x89PNG\r\n\x1A\n".b)
end

Then('the page source lists the app package') do
  expect(@source).to include(AppiumAndroid::AppiumConfig::APP_PACKAGE)
end

When('I long press the middle of the screen') do
  AppiumAndroid::Gestures.long_press($driver.driver, at: [0.5, 0.5], hold: 1.0)
end

When('I press the Back button if a pop-up opened') do
  # A long press may open a context menu or nothing at all, depending on what is under the finger.
  $driver.driver.back unless converter_visible?
end

def converter_visible?
  home_screen.loaded?
rescue Selenium::WebDriver::Error::NoSuchElementError
  false
end
