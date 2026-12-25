# frozen_string_literal: true

# Swipes start near the screen edge, which is what opens the navigation drawer on Android.
When('I swipe from left to right') do
  AndroidAutomation::Gestures.swipe($driver.driver, from: [0.01, 0.5], to: [0.8, 0.5], hold: 0.3)
end

When('I swipe from right to left') do
  AndroidAutomation::Gestures.swipe($driver.driver, from: [0.99, 0.5], to: [0.2, 0.5], hold: 0.3)
end
