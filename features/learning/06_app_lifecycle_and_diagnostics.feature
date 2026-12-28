@learning @lifecycle
Feature: App lifecycle and device diagnostics
  Appium can stop, start and inspect the app and the phone, not only tap on screens. These are the
  calls a framework uses to reset state between tests, to check which device it got, and to collect
  evidence when something goes wrong.

  Background:
    Given the converter is open

  Scenario: Terminate the app and start it again
    When I terminate the app
    Then the app is not running
    When I activate the app
    Then the app is in the foreground
    And the converter is open

  Scenario: Read the device under test
    Then the device reports Android API level 26 or newer
    And the device reports a screen size

  Scenario: The notification shade opens over the app and closes with Back
    When I open the notification shade
    And I press the Back button
    Then the app is in the foreground

  Scenario: Save evidence from the current screen
    When I save a screenshot and the page source
    Then the screenshot is a PNG image
    And the page source lists the app package

  Scenario: A long press keeps the app open
    When I long press the middle of the screen
    And I press the Back button if a pop-up opened
    Then the app is in the foreground
