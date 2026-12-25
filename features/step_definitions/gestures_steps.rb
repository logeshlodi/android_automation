# frozen_string_literal: true

# Android side panels (DrawerLayout) open only for a swipe that starts on the screen edge, and the
# finger has to rest there briefly. A swipe that starts inside an open panel closes it instead.
When('I swipe in from the left edge') do
  AndroidAutomation::Gestures.swipe($driver.driver, from: [0.01, 0.5], to: [0.8, 0.5], hold: 0.3)
end

When('I swipe in from the right edge') do
  AndroidAutomation::Gestures.swipe($driver.driver, from: [0.99, 0.5], to: [0.2, 0.5], hold: 0.3)
end

When('I swipe from right to left') do
  AndroidAutomation::Gestures.swipe($driver.driver, from: [0.8, 0.5], to: [0.1, 0.5])
end

When('I swipe from left to right') do
  AndroidAutomation::Gestures.swipe($driver.driver, from: [0.3, 0.5], to: [0.95, 0.5])
end
