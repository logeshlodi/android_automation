# frozen_string_literal: true

module AndroidAutomation
  module Screens
    # The converter screen the app opens on (default: Length, Foot to Centimeter).
    class HomeScreen < BaseScreen
      SEARCH_ICON = { id: 'action_search' }.freeze
      FAVORITES_ICON = { id: 'action_add_favorites' }.freeze
      MENU_ICON = { accessibility_id: 'Open navigation drawer' }.freeze
      UNIT_PICKERS = { id: 'select_unit_spinner' }.freeze
      KEYPAD = { id: 'keypad' }.freeze
      RESULT = { id: 'target_value' }.freeze
      SWITCH_UNITS = { id: 'img_switch' }.freeze
      SHOW_ALL = { id: 'btn_show_all' }.freeze

      def loaded?
        element(SEARCH_ICON).displayed? && element(FAVORITES_ICON).displayed?
      end

      def left_unit = elements(UNIT_PICKERS)[0].text
      def right_unit = elements(UNIT_PICKERS)[1].text
      def result = element(RESULT).text
      def show_all_enabled? = element(SHOW_ALL).enabled?

      # Fluent interface: actions that stay on this screen return self, so calls can be chained:
      #   home.enter('12').switch_units.result
      def enter(number)
        keypad = element(KEYPAD)
        number.each_char { |key| keypad.find_element(xpath: ".//android.widget.Button[@text='#{key}']").click }
        self
      end

      def switch_units
        tap_on(SWITCH_UNITS)
        self
      end

      def select_left_unit(name) = select_unit(0, name)
      def select_right_unit(name) = select_unit(1, name)

      # Waits for the result instead of reading it once: the app updates it after the last key press.
      def wait_for_result(expected, timeout: DEFAULT_TIMEOUT)
        wait_until(timeout: timeout, message: "result never became #{expected.inspect} (last: #{result.inspect})") do
          result == expected
        end
        self
      end

      # Actions that open another screen return that screen object.
      def open_menu
        tap_on(MENU_ICON)
        MenuDrawer.new(driver)
      end

      private

      def select_unit(index, name)
        elements(UNIT_PICKERS)[index].click
        scroll_to_text(name).click
        self
      end
    end
  end
end
