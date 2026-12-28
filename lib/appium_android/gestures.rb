# frozen_string_literal: true

module AppiumAndroid
  # Touch gestures built on W3C Actions.
  #
  # Why: Appium::TouchAction (the old JSONWP "touch/perform" API) was removed in Appium 2 and in
  # appium_lib 12+. W3C Actions describe a gesture as a virtual finger: move, press, pause, move, lift.
  # Points are given as fractions of the screen (0.0 to 1.0) so a step works on any screen size.
  module Gestures
    module_function

    # @param driver [#window_size, #action] the Appium core driver ($driver.driver)
    # @param from [Array(Float, Float)] start point as [x_ratio, y_ratio]
    # @param to [Array(Float, Float)] end point as [x_ratio, y_ratio]
    # @param duration [Float] seconds the finger takes to travel; slower swipes are more reliable
    # @param hold [Float] seconds to keep the finger down before moving. Side menus (DrawerLayout)
    #   recognise an edge swipe more reliably when the finger rests on the edge first.
    def swipe(driver, from:, to:, duration: 0.6, hold: 0.1)
      size = driver.window_size
      start_x, start_y = to_point(size, from)
      end_x, end_y = to_point(size, to)

      driver.action
            .move_to_location(start_x, start_y, duration: 0)
            .pointer_down(:left)
            .pause(duration: hold)
            .move_to_location(end_x, end_y, duration: duration)
            .pointer_up(:left)
            .perform
    end

    # Presses and holds one point: the gesture behind context menus, drag handles and "copy" pop-ups.
    #
    # @param at [Array(Float, Float)] the point as [x_ratio, y_ratio]
    # @param hold [Float] seconds to keep the finger down; Android treats about 0.5 s and more as a long press
    def long_press(driver, at:, hold: 1.0)
      raise ArgumentError, "hold #{hold.inspect} must be at least 0.5 seconds" unless hold.is_a?(Numeric) && hold >= 0.5

      x, y = to_point(driver.window_size, at)
      driver.action
            .move_to_location(x, y, duration: 0)
            .pointer_down(:left)
            .pause(duration: hold)
            .pointer_up(:left)
            .perform
    end

    # Converts a [x_ratio, y_ratio] pair into pixel coordinates that stay on the screen.
    def to_point(size, ratio)
      x_ratio, y_ratio = ratio
      [x_ratio, y_ratio].each do |axis_ratio|
        unless axis_ratio.is_a?(Numeric) && axis_ratio.between?(0.0, 1.0)
          raise ArgumentError, "ratio #{axis_ratio.inspect} must be between 0.0 and 1.0"
        end
      end

      [(size.width * x_ratio).round.clamp(0, size.width - 1),
       (size.height * y_ratio).round.clamp(0, size.height - 1)]
    end
  end
end
