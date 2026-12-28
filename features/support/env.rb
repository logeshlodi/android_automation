# frozen_string_literal: true

# Cucumber loads env.rb before any other file in features/support, so it is the place to
# require libraries and create the Appium driver object (the session itself starts in hooks.rb).
require 'appium_lib'
require 'fileutils'
require 'rspec/expectations'
require 'pry' if ENV['DEBUG'] # DEBUG=1 bundle exec cucumber ... then use binding.pry while debugging
require_relative '../../lib/appium_android'

World(RSpec::Matchers)

# Creates $driver (global_driver = true). No connection is made until $driver.start_driver.
Appium::Driver.new(AppiumAndroid::AppiumConfig.options, true)
CONVERTER_DRIVER = $driver

# A second driver for Appium's ApiDemos app (features/learning/07, tag @apidemos). It is not global:
# hooks.rb puts it in $driver for those scenarios only, then puts the converter's driver back.
APIDEMOS_DRIVER = Appium::Driver.new(AppiumAndroid::AppiumConfig.options(ENV, app: :apidemos), false)

# Makes $driver methods (find_element, text, exists, ...) callable directly inside step definitions.
# Simple for learning; the trade-off is that every Ruby object gets these methods. The screen objects
# in the learning path show the cleaner alternative of passing the driver explicitly.
Appium.promote_appium_methods Object

# System pop-ups can cover the app when a scenario starts. Handling them in one place keeps every
# scenario starting on the app itself; dealing with system UI is part of mobile testing.
#   android:id/button1   "OK" on Android 14+'s "This app was built for an older version of Android"
#                        (this app targets SDK 23); it usually shows on the first launch after install
#   android:id/aerr_wait "Wait" on "<some app> isn't responding", which slow CI emulators show now and then
SYSTEM_DIALOG_BUTTONS = %w[android:id/button1 android:id/aerr_wait].freeze

# @param ready [Hash] a locator that is on the app's first screen (the converter's search button by default)
def dismiss_system_dialogs(timeout: 20, ready: { id: 'action_search' })
  $driver.no_wait # find_elements returns at once instead of waiting the implicit wait
  Selenium::WebDriver::Wait.new(timeout: timeout, interval: 0.5,
                                message: 'the app did not appear (still covered by a system dialog?)').until do
    SYSTEM_DIALOG_BUTTONS.each { |id| $driver.find_elements(id: id).first&.click }
    $driver.find_elements(**ready).any?
  end
ensure
  $driver.set_implicit_wait($driver.default_wait)
end

# Scrolls a picker list from the top until a row with the text appears, then taps it.
# Stops when the screen no longer changes, which means the end of the list was reached.
def find_in_list(value)
  core = $driver.driver
  3.times { AppiumAndroid::Gestures.swipe(core, from: [0.5, 0.2], to: [0.5, 0.8]) }
  current_screen = get_source
  previous_screen = ''
  until exists { text(value) } || current_screen == previous_screen
    AppiumAndroid::Gestures.swipe(core, from: [0.5, 0.8], to: [0.5, 0.4], duration: 1.0)
    previous_screen = current_screen
    current_screen = get_source
  end

  raise "Can't find element with text #{value}" unless exists { text(value) }

  text(value).click
end
