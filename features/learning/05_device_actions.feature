@learning @device
Feature: Device actions
  Things a user does to the phone rather than to the app: rotate it, leave the app and come back,
  press the system Back button.

  Background:
    Given the converter is open

  Scenario: The typed value survives rotating the phone
    When I enter "3"
    And I rotate the device to landscape
    Then the result is "91.44"
    And I rotate the device to portrait

  Scenario: The app comes back after being sent to the background
    When I enter "2"
    And I send the app to the background for 2 seconds
    Then the app is in the foreground
    And the result is "60.96"

  Scenario: Back closes the side menu
    When I press on Menu icon
    And I press the Back button
    Then the converter is open
