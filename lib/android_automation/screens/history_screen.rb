# frozen_string_literal: true

module AndroidAutomation
  module Screens
    # History of earlier conversions, newest first.
    class HistoryScreen < BaseScreen
      LIST = { id: 'history_conversion_list' }.freeze
      ROW = { id: 'history_single_line' }.freeze
      ROW_HINT = { id: 'history_item_hint' }.freeze
      ROW_DELETE = { id: 'deleteIcon' }.freeze
      EMPTY_TEXT = 'No history right now'

      def categories
        rows.map { |row| row.find_element(**ROW_HINT).text }
      end

      def delete(position)
        rows.fetch(position - 1).find_element(**ROW_DELETE).click
        self
      end

      def empty?
        driver.exists { driver.text(EMPTY_TEXT) }
      end

      private

      def rows
        return [] unless driver.exists { element(LIST) }

        element(LIST).find_elements(**ROW)
      end
    end
  end
end
