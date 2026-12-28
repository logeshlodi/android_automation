# frozen_string_literal: true

# Steps for features/learning/07 (tag @apidemos): the interactions the converter app has no screen for.
# hooks.rb starts these scenarios on Appium's ApiDemos app; every call goes through $driver explicitly.

def demos
  AppiumAndroid::Screens::ApiDemosScreen.new($driver)
end

def core
  $driver.driver
end

Given('ApiDemos is open') do
  expect($driver.find_elements(accessibility_id: 'Views')).not_to be_empty
end

When(/^I open "([^"]+)"((?: then "[^"]+")*)$/) do |first, rest|
  demos.open(first, *rest.scan(/"([^"]+)"/).flatten)
end

# ---- lists and scrolling ----

When('I scroll to {string}') do |label|
  demos.row(label) # UiScrollable scrolls until the row is visible
end

Then('the row {string} is on the screen') do |label|
  expect($driver.find_elements(uiautomator: "new UiSelector().text(\"#{label}\")")).not_to be_empty
end

Then('the row {string} is no longer on the screen') do |label|
  expect($driver.find_elements(uiautomator: "new UiSelector().text(\"#{label}\")")).to be_empty
end

When(/^I scroll the list (down|up) with a gesture$/) do |direction|
  list = $driver.find_element(class_name: 'android.widget.ListView')
  # "mobile: scrollGesture" is UiAutomator2's own scroll: an element, a direction and how far (percent).
  core.execute_script('mobile: scrollGesture', { elementId: list.ref.last, direction: direction, percent: 3.0 })
end

# ---- typing and the keyboard ----

Then('I see the {string} field') do |short_id|
  expect(demos.by_id(short_id)).to be_displayed
end

When('I type {string} into the {string} field') do |text, short_id|
  field = demos.by_id(short_id)
  field.click
  field.send_keys(text)
end

Then('the {string} field shows {string}') do |short_id, text|
  expect(demos.by_id(short_id).text).to eq(text)
end

When('I hide the keyboard') do
  core.hide_keyboard if core.keyboard_shown?
end

Then('the keyboard is hidden') do
  expect(core.keyboard_shown?).to be(false)
end

# ---- checkboxes, radio buttons, toggles and switches ----

When('I tap {string}') do |short_id|
  demos.by_id(short_id).click
end

Then(/^"([^"]+)" is (checked|not checked)$/) do |short_id, state|
  expect(demos.checked?(demos.by_id(short_id))).to eq(state == 'checked')
end

def first_switch
  $driver.find_element(uiautomator: 'new UiSelector().className("android.widget.Switch").instance(0)')
end

When('I flip the first switch') do
  first_switch.click
end

Then(/^the first switch is (on|off)$/) do |state|
  expect(demos.checked?(first_switch)).to eq(state == 'on')
end

# ---- spinner ----

When('I pick {string} from the {string} spinner') do |value, short_id|
  demos.by_id(short_id).click
  # The choices open in a short pop-up list, so find the row by its text (the implicit wait covers the
  # pop-up opening). Dec 2026: UiScrollable now and then took the screen behind the pop-up as "the first
  # scrollable" and missed the row.
  escaped = AppiumAndroid::Screens::ApiDemosScreen.escape(value)
  $driver.find_element(uiautomator: "new UiSelector().text(\"#{escaped}\")").click
end

Then('the {string} spinner shows {string}') do |short_id, value|
  expect(demos.by_id(short_id).find_element(class: 'android.widget.TextView').text).to eq(value)
end

# ---- alerts ----

When('I tap the button {string}') do |label|
  demos.row(label).click
end

Then('an alert is open') do
  expect($driver.find_elements(id: 'android:id/alertTitle')).not_to be_empty
end

When('I tap {string} in the alert') do |label|
  $driver.find_element(uiautomator: "new UiSelector().text(\"#{label}\")").click
end

Then('no alert is open') do
  $driver.no_wait
  expect($driver.find_elements(id: 'android:id/alertTitle')).to be_empty
ensure
  $driver.set_implicit_wait($driver.default_wait)
end

When('I choose {string} in the alert') do |item|
  $driver.find_element(uiautomator: "new UiSelector().text(\"#{item}\")").click
end

Then('the alert says {string}') do |message|
  expect($driver.find_element(id: 'android:id/message').text).to eq(message)
end

# ---- long press, drag and drop ----

When('I long press {string}') do |label|
  row = demos.row(label)
  core.execute_script('mobile: longClickGesture', { elementId: row.ref.last, duration: 1500 })
end

Then('I see {string}') do |text|
  expect($driver.find_elements(uiautomator: "new UiSelector().text(\"#{text}\")")).not_to be_empty
end

When('I drag {string} onto {string}') do |from_id, to_id|
  source = demos.by_id(from_id)
  target = demos.by_id(to_id).rect
  # "mobile: dragGesture": press the element, move to the end point, release.
  core.execute_script('mobile: dragGesture', { elementId: source.ref.last,
                                               endX: target.x + (target.width / 2), endY: target.y + (target.height / 2),
                                               speed: 1000 })
end

Then('the {string} text is {string}') do |short_id, text|
  Selenium::WebDriver::Wait.new(timeout: 5, message: "#{short_id} never said #{text.inspect}")
                           .until { demos.by_id(short_id).text == text }
end

# ---- context switching ----

# The app's own WebView. Dec 2026: CI also listed WEBVIEW_com.google.android.gms (Play services), which
# chromedriver cannot attach to, so pick the context named after ApiDemos' package.
def webview_context
  own = "WEBVIEW_#{AppiumAndroid::Screens::ApiDemosScreen::PACKAGE}"
  core.available_contexts.find { |name| name == own }
end

Then('the app offers a WEBVIEW context') do
  context = nil
  Selenium::WebDriver::Wait.new(timeout: 30, message: 'no WebView context for ApiDemos appeared')
                           .until { context = webview_context }
  log("Contexts: #{core.available_contexts.join(', ')}")
  expect(context).to start_with('WEBVIEW')
end

When('I switch to the WEBVIEW context') do
  core.set_context(webview_context)
end

Then('the web page has a body') do
  # In a WEBVIEW context the session speaks to Chrome's driver: CSS selectors and JavaScript work.
  expect(core.execute_script('return document.readyState')).to eq('complete')
  expect(core.find_elements(css: 'body')).not_to be_empty
end

When('I switch back to the native app') do
  core.set_context('NATIVE_APP')
end

Then('the current context is {string}') do |name|
  expect(core.current_context).to eq(name)
end
