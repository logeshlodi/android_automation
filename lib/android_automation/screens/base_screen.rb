# frozen_string_literal: true

module AndroidAutomation
  module Screens
    # Parent of every screen object.
    #
    # Screen Object Model (the mobile name for Page Object Model): each screen of the app gets one class
    # that knows its locators and offers actions in the user's words. Steps then read like the feature
    # file, and a changed locator is fixed in one place instead of in every step that used it.
    class BaseScreen
      DEFAULT_TIMEOUT = 10

      # @param driver [Appium::Driver] passed in explicitly (dependency injection) instead of using $driver,
      #   so a screen can be created with any driver, including a fake one in unit tests
      def initialize(driver)
        @driver = driver
      end

      private

      attr_reader :driver

      # @param locator [Hash] one strategy and its value, e.g. { id: 'btn_show_all' }
      def element(locator)
        driver.find_element(**locator)
      end

      def elements(locator)
        driver.find_elements(**locator)
      end

      def tap_on(locator)
        element(locator).click
      end

      # Explicit wait: polls the block until it returns a truthy value or the timeout passes.
      # Use it for conditions (a text changes, an element goes away), not for plain lookups,
      # which the implicit wait already covers.
      def wait_until(timeout: DEFAULT_TIMEOUT, message: 'condition was not met', &)
        Selenium::WebDriver::Wait.new(timeout: timeout, interval: 0.25, message: message,
                                      ignore: Selenium::WebDriver::Error::NoSuchElementError).until(&)
      end

      # UiAutomator2-only locator: Android scrolls the list itself until the row is visible.
      # One server call instead of a swipe-and-check loop in Ruby (compare find_in_list in env.rb).
      def scroll_to_text(text)
        element(uiautomator: 'new UiScrollable(new UiSelector().scrollable(true))' \
                             ".scrollIntoView(new UiSelector().text(\"#{text}\"))")
      end
    end
  end
end
