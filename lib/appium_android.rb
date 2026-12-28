# frozen_string_literal: true

# Plain Ruby helpers shared by the Cucumber steps (features/) and the unit tests (spec/).
# Keeping them out of features/support means they can be loaded and tested without Cucumber or a phone.
require_relative 'appium_android/appium_config'
require_relative 'appium_android/gestures'
require_relative 'appium_android/page_summary'
require_relative 'appium_android/locator'
require_relative 'appium_android/screens/base_screen'
require_relative 'appium_android/screens/home_screen'
require_relative 'appium_android/screens/menu_drawer'
require_relative 'appium_android/screens/history_screen'
require_relative 'appium_android/screens/api_demos_screen'
