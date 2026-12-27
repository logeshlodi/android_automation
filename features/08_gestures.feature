@gestures
Feature: User able to use gestures

  Scenario: User able to swipe to open Left side menu
    Given I land on home screen
    When I swipe in from the left edge
    Then I should see left side menu
    When I swipe from right to left
    Then I see "Length" as a current unit converter

  Scenario: User able to swipe to open Calculator
    Given I land on home screen
    When I swipe in from the right edge
    Then I see "Calculator" as a current unit converter
    When I swipe from left to right
    Then I see "Length" as a current unit converter
