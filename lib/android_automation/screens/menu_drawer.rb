# frozen_string_literal: true

module AndroidAutomation
  module Screens
    # The navigation drawer that slides in from the left.
    class MenuDrawer < BaseScreen
      # Which screen object each menu item leads to; anything else is a converter category.
      DESTINATIONS = { 'History' => 'HistoryScreen' }.freeze

      def open(item)
        menu_row(item).click
        Screens.const_get(DESTINATIONS.fetch(item, 'HomeScreen')).new(driver)
      end

      private

      # Rows further down (Time, Speed, ...) are off screen, so scroll them into view first.
      def menu_row(item)
        scroll_to_text(item)
      end
    end
  end
end
