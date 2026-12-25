@learning @screen_objects
Feature: Screen objects
  The same checks as home_screen.feature, written against screen object classes
  (lib/android_automation/screens) instead of raw locators in the steps.

  Background:
    Given the converter is open

  Scenario: Default units
    Then the converter shows "Foot" to "Centimeter"

  Scenario: Switch units with a fluent chain
    When I switch the units
    Then the converter shows "Centimeter" to "Foot"

  Scenario: Pick a unit from a long list by scrolling
    When I pick "Mile" as the from unit
    And I enter "1"
    Then the result is "160 934.4"

  Scenario: Navigate to another category
    When I open the "Volume" converter
    And I pick "Cup" as the to unit
    And I enter "1"
    Then the result is "15.1416"
