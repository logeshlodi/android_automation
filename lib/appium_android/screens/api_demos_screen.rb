# frozen_string_literal: true

module AppiumAndroid
  module Screens
    # Appium's ApiDemos app (features/learning/07): one screen object for its menu lists and the demo
    # screens behind them. Every demo is reached the way a user does, by scrolling a list and tapping.
    class ApiDemosScreen < BaseScreen
      PACKAGE = AppiumConfig::APIDEMOS_PACKAGE

      # The UiAutomator selector that scrolls the first scrollable list until a row with this text shows.
      def self.scroll_to(text)
        raise ArgumentError, 'text must not be empty' if text.to_s.strip.empty?

        escaped = text.gsub(/["\\]/) { |char| "\\#{char}" }
        'new UiScrollable(new UiSelector().scrollable(true)).setMaxSearchSwipes(20)' \
          ".scrollIntoView(new UiSelector().text(\"#{escaped}\"))"
      end

      # Taps each label in turn: open('Views', 'Controls', '1. Light Theme').
      def open(*labels)
        labels.each { |label| tap_row(label) }
        self
      end

      # Scrolls to a row and taps it until the screen changes. Dec 2026: on CI a tap that landed while
      # the list was still settling after the scroll only stopped the list, so the test stayed on the
      # Views menu ("Switches", "WebView"). Tapping again, up to three times, fixes that.
      def tap_row(label)
        found = row(label)
        3.times do
          found.click
          return if gone?(found)
        end
        raise "tapping '#{label}' did not open it"
      end

      # Scrolls to a row and returns it without tapping.
      def row(label)
        driver.find_element(uiautomator: self.class.scroll_to(label))
      end

      # An element of the app by its short resource id, for example by_id('check1').
      def by_id(short_id)
        driver.find_element(id: "#{PACKAGE}:id/#{short_id}")
      end

      # True once the row is off the screen (the next screen opened), false if it is still there after a moment.
      def gone?(element, timeout: 3)
        Selenium::WebDriver::Wait.new(timeout: timeout, interval: 0.25, ignore: []).until { !element.displayed? }
      rescue Selenium::WebDriver::Error::StaleElementReferenceError, Selenium::WebDriver::Error::NoSuchElementError
        true
      rescue Selenium::WebDriver::Error::TimeoutError
        false
      end

      def checked?(element)
        element.attribute('checked') == 'true'
      end
    end
  end
end
