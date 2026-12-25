# frozen_string_literal: true

# Plain Ruby helpers shared by the Cucumber steps (features/) and the unit tests (spec/).
# Keeping them out of features/support means they can be loaded and tested without Cucumber or a phone.
require_relative 'android_automation/appium_config'
require_relative 'android_automation/gestures'
require_relative 'android_automation/page_summary'
