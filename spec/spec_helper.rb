# frozen_string_literal: true

require 'appium_lib_core'
require_relative '../lib/appium_android'

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.order = :random
end
