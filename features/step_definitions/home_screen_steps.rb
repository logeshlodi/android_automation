# frozen_string_literal: true

# Steps use Cucumber Expressions ({string}, {int}) where a plain parameter is enough, and keep
# regular expressions where they add something (alternatives like enabled|disabled, 1st/2nd/3rd).

def unit_pickers
  find_elements(id: 'select_unit_spinner')
end

def history_rows
  find_element(id: 'history_conversion_list').find_elements(id: 'history_single_line')
end

Then('Left Unit picker value should be {string}') do |value|
  expect(unit_pickers[0].text).to eq(value)
end

Then('Right Unit picker value should be {string}') do |value|
  expect(unit_pickers[1].text).to eq(value)
end

Then(/^Show All button should be (enabled|disabled)$/) do |state|
  expect(find_element(id: 'btn_show_all').enabled?).to eq(state == 'enabled')
end

When('I type {string} on application keyboard') do |target|
  keypad = find_element(id: 'keypad')
  target.each_char do |digit|
    # Relative XPath (.//) searches inside the keypad only; the old "//" searched the whole screen.
    keypad.find_element(xpath: ".//android.widget.Button[@text='#{digit}']").click
  end
end

Then('I should see result as {string}') do |result|
  expect(find_element(id: 'target_value').text).to eq(result)
end

Then('I press Add to Favorites icon') do
  find_element(id: 'action_add_favorites').click
end

Then('I press on Favorite conversions') do
  text('Favorite conversions').click
end

Then('I verify {string} added to Favorite conversions list') do |unit_type|
  expect(find_element(id: 'favorites_item_hint').text).to eq(unit_type)
end

Then('I press on search icon') do
  find_element(id: 'action_bar').find_element(id: 'action_search').click
end

Then('I type {string} in search field') do |search_text|
  find_element(id: 'search_src_text').click
  # Key presses, like a user on the keyboard. send_keys on the element sets the whole text at once,
  # and the search list did not appear for that on the emulator.
  $driver.driver.action.send_keys(search_text).perform
end

Then('I pick {string} from the search results') do |name|
  # Typing filters the conversions in a list under the search box. Pressing Enter (the old
  # "press return button on soft keyboard" step) closed the search without opening one, so tap the
  # matching row; the search box itself also shows the text, so it is left out of the locator.
  row = nil
  begin
    Selenium::WebDriver::Wait.new(timeout: 10, interval: 0.5, message: "no search result \"#{name}\"").until do
      row = find_elements(xpath: "//*[@text='#{name}' and not(contains(@resource-id, 'search_src_text'))]").first
    end
  rescue Selenium::WebDriver::Error::TimeoutError
    log(AndroidAutomation::PageSummary.lines(get_source, limit: 400).last(60).join("\n")) if ENV['CI']
    raise
  end
  row.click
end

Then('I see {string} as a current unit converter') do |current_unit|
  # Searches the whole screen ("//"), not just the toolbar: the Calculator title lives in the
  # right-hand side panel that the swipe opens, outside the action bar.
  title = find_element(xpath: "//android.widget.TextView[@text='#{current_unit}']")
  expect(title).to be_displayed
end

Then('I select {string} from the left unit picker') do |value|
  unit_pickers[0].click
  find_in_list(value)
end

Then('I select {string} from the right unit picker') do |value|
  unit_pickers[1].click
  find_in_list(value)
end

Then('I select {string} from menu') do |value|
  text(value).click
end

When('I press on unit switch button') do
  find_element(id: 'img_switch').click
end

Then('I should see text {string}') do |value|
  text(value)
end

Then(/^I verify that (\d+)(?:st|nd|rd|th)? result in history is "([^"]*)"$/) do |index, expected|
  actual = history_rows[index.to_i - 1].find_element(id: 'history_item_hint').text
  expect(actual).to eq(expected)
end

When(/^I press delete from history at (\d+)(?:st|nd|rd|th)? row$/) do |index|
  history_rows[index.to_i - 1].find_element(id: 'deleteIcon').click
end
