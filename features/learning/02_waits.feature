@learning @waits
Feature: Waits
  Implicit wait: every find_element retries for IMPLICIT_WAIT seconds (set in AppiumConfig).
  Explicit wait: wait for a condition, such as a text changing, with a timeout and a clear message.
  Never use sleep: it is either too short (flaky) or too long (slow).

  Background:
    Given I land on home screen

  Scenario: Wait until the result shows the converted value
    When I type "5" on application keyboard
    Then the result becomes "152.4" within 5 seconds

  Scenario: Wait until history is empty after deleting the only entry
    Given I have converted "1" in the Length converter
    When I open "History" from the menu
    And I delete history entry 1
    Then history becomes empty within 5 seconds
