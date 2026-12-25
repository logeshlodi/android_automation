# frozen_string_literal: true

Given('I land on home screen') do
  # find_element waits up to the implicit wait (IMPLICIT_WAIT, 10 s by default) for each element.
  # Waiting for the keypad too means the screen has finished loading before the first gesture.
  find_element(id: 'action_search')
  find_element(id: 'action_add_favorites')
  expect(find_element(id: 'keypad')).to be_displayed
end

When('I press on Menu icon') do
  # accessibility_id is the content-description of the element: stable and language-neutral on most apps.
  find_element(accessibility_id: 'Open navigation drawer').click
end

Then('I should see left side menu') do
  # A menu row, not the title: "Unit Converter" is also the toolbar title, so it passed with the menu closed.
  expect(text('Favorite conversions')).to be_displayed
end

When('I press on My conversions button') do
  text('My conversions').click
end

Then('I land on My Conversions screen') do
  text('No personal conversion created yet')
end
