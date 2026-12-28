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
        labels.each { |label| row(label).click }
        self
      end

      # Scrolls to a row and returns it without tapping.
      def row(label)
        driver.find_element(uiautomator: self.class.scroll_to(label))
      end

      # An element of the app by its short resource id, for example by_id('check1').
      def by_id(short_id)
        driver.find_element(id: "#{PACKAGE}:id/#{short_id}")
      end

      def checked?(element)
        element.attribute('checked') == 'true'
      end
    end
  end
end
