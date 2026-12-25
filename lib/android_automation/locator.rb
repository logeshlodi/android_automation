# frozen_string_literal: true

module AndroidAutomation
  # Turns the strategy names used in feature files into the keys find_element expects.
  module Locator
    STRATEGIES = {
      'id' => :id,                             # resource-id, the package prefix is added by UiAutomator2
      'accessibility id' => :accessibility_id, # content-description; also works on iOS (accessibilityIdentifier)
      'xpath' => :xpath,                       # flexible but slowest: the whole UI tree is serialised to XML
      'class name' => :class_name,             # Android widget class, usually matches many elements
      'uiautomator' => :uiautomator            # Android UiSelector Java expression, fast and powerful, Android only
    }.freeze

    module_function

    def build(strategy, value)
      key = STRATEGIES.fetch(strategy.downcase) do
        raise ArgumentError, "unknown strategy #{strategy.inspect}; use one of #{STRATEGIES.keys.join(', ')}"
      end
      { key => value }
    end
  end
end
