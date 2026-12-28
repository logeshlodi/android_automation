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

        escaped = escape(text)
        'new UiScrollable(new UiSelector().scrollable(true)).setMaxSearchSwipes(20)' \
          ".scrollIntoView(new UiSelector().text(\"#{escaped}\"))"
      end

      # A row of an ApiDemos menu list (android:id/text1) with exactly this text, without scrolling.
      def self.list_row(text)
        "new UiSelector().resourceId(\"android:id/text1\").text(\"#{escape(text)}\")"
      end

      def self.escape(text)
        text.gsub(/["\\]/) { |char| "\\#{char}" }
      end

      # Taps each label in turn: open('Views', 'Controls', '1. Light Theme').
      def open(*labels)
        labels.each { |label| tap_row(label) }
        self
      end

      # Scrolls to a row and taps it once the list has stopped moving. Dec 2026: on CI a tap straight
      # after UiScrollable's scroll landed while the list was still settling, and so stopped the list or
      # opened the row below ("System UI Visibility" instead of "Switches"). If the row is still listed a
      # moment after the tap, tap again, up to three times, always on a fresh lookup of the row.
      def tap_row(label)
        row(label)
        3.times do
          still_row(label).click
          return if gone?(label)
        end
        raise "tapping '#{label}' did not open it"
      end

      # The menu row once it holds still: the same position on two reads in a row.
      def still_row(label, timeout: 5)
        last = nil
        Selenium::WebDriver::Wait.new(timeout: timeout, interval: 0.3).until do
          found = driver.find_element(uiautomator: self.class.list_row(label))
          rect = found.rect
          settled = rect == last
          last = rect
          settled ? found : nil
        end
      end

      # Scrolls to a row and returns it without tapping.
      def row(label)
        driver.find_element(uiautomator: self.class.scroll_to(label))
      end

      # An element of the app by its short resource id, for example by_id('check1').
      def by_id(short_id)
        driver.find_element(id: "#{PACKAGE}:id/#{short_id}")
      end

      # True once no menu row with this text is listed (the next screen opened), false if one still is.
      def gone?(label, timeout: 5)
        without_implicit_wait do
          Selenium::WebDriver::Wait.new(timeout: timeout, interval: 0.25)
                                   .until { driver.find_elements(uiautomator: self.class.list_row(label)).empty? }
        end
        true
      rescue Selenium::WebDriver::Error::TimeoutError
        false
      end

      def checked?(element)
        element.attribute('checked') == 'true'
      end

      private

      # find_elements returns at once instead of waiting the implicit wait for rows that are not there.
      def without_implicit_wait
        driver.no_wait
        yield
      ensure
        driver.set_implicit_wait(driver.default_wait)
      end
    end
  end
end
