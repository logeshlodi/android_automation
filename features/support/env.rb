# frozen_string_literal: true

# Cucumber loads env.rb before any other file in features/support, so it is the place to
# require libraries and create the Appium driver object (the session itself starts in hooks.rb).
require 'appium_lib'
require 'fileutils'
require 'rspec/expectations'
require 'pry' if ENV['DEBUG'] # DEBUG=1 bundle exec cucumber ... then use binding.pry while debugging
require_relative '../../lib/android_automation'

World(RSpec::Matchers)

# Creates $driver (global_driver = true). No connection is made until $driver.start_driver.
Appium::Driver.new(AndroidAutomation::AppiumConfig.options, true)

# Makes $driver methods (find_element, text, exists, ...) callable directly inside step definitions.
# Simple for learning; the trade-off is that every Ruby object gets these methods. The screen objects
# in the learning path show the cleaner alternative of passing the driver explicitly.
Appium.promote_appium_methods Object

# Android 14+ shows "This app was built for an older version of Android" over apps with an old
# targetSdk (this one targets 23), usually on the first launch after install. Tap OK whenever it
# appears so every scenario starts on the app itself. Handling system pop-ups is part of mobile testing.
def dismiss_old_android_warning(timeout: 15)
  $driver.no_wait # find_elements returns at once instead of waiting the implicit wait
  Selenium::WebDriver::Wait.new(timeout: timeout, interval: 0.5,
                                message: 'neither the app nor the old-Android warning appeared').until do
    $driver.find_elements(id: 'android:id/button1').first&.click
    $driver.find_elements(id: 'action_search').any?
  end
ensure
  $driver.set_implicit_wait($driver.default_wait)
end

# Scrolls a picker list from the top until a row with the text appears, then taps it.
# Stops when the screen no longer changes, which means the end of the list was reached.
def find_in_list(value)
  core = $driver.driver
  3.times { AndroidAutomation::Gestures.swipe(core, from: [0.5, 0.2], to: [0.5, 0.8]) }
  current_screen = get_source
  previous_screen = ''
  until exists { text(value) } || current_screen == previous_screen
    AndroidAutomation::Gestures.swipe(core, from: [0.5, 0.8], to: [0.5, 0.4], duration: 1.0)
    previous_screen = current_screen
    current_screen = get_source
  end

  raise "Can't find element with text #{value}" unless exists { text(value) }

  text(value).click
end
