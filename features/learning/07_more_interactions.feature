@learning @apidemos
Feature: Every other mobile interaction, on Appium's ApiDemos app
  The converter has no checkboxes, switches, spinners, alerts, drag and drop or WebView, so these
  scenarios use ApiDemos, the demo app the Appium project publishes for exactly this purpose
  (scripts/get-apidemos.sh downloads it). Each screen is reached the way a user does: scroll a list
  and tap a row.

  Background:
    Given ApiDemos is open

  Scenario: Lists: tap through two menu lists to a screen
    When I open "Views" then "Controls" then "1. Light Theme"
    Then I see the "edit" field

  Scenario: Scroll a long list until a row appears
    When I open "Views"
    And I scroll to "WebView"
    Then the row "WebView" is on the screen

  Scenario: Swipe-scroll with a gesture and come back
    When I open "Views"
    And I scroll the list down with a gesture
    Then the row "Animation" is no longer on the screen
    When I scroll the list up with a gesture
    Then the row "Animation" is on the screen

  Scenario: Type into a field and hide the keyboard
    When I open "Views" then "Controls" then "1. Light Theme"
    And I type "Hello Appium" into the "edit" field
    Then the "edit" field shows "Hello Appium"
    When I hide the keyboard
    Then the keyboard is hidden

  Scenario: Checkboxes, radio buttons and toggle buttons
    When I open "Views" then "Controls" then "1. Light Theme"
    And I tap "check1"
    Then "check1" is checked
    And "check2" is not checked
    When I tap "radio2"
    Then "radio2" is checked
    And "radio1" is not checked
    When I tap "toggle1"
    Then "toggle1" is checked

  Scenario: A switch turns on and off
    When I open "Views" then "Switches"
    And I flip the first switch
    Then the first switch is on
    When I flip the first switch
    Then the first switch is off

  Scenario: Pick a value from a spinner (dropdown)
    When I open "Views" then "Controls" then "1. Light Theme"
    And I pick "Mars" from the "spinner1" spinner
    Then the "spinner1" spinner shows "Mars"

  Scenario: An alert with OK and Cancel
    When I open "App" then "Alert Dialogs"
    And I tap the button "OK Cancel dialog with a message"
    Then an alert is open
    When I tap "Cancel" in the alert
    Then no alert is open

  Scenario: An alert with a list of choices
    When I open "App" then "Alert Dialogs"
    And I tap the button "List dialog"
    And I choose "Command two" in the alert
    Then the alert says "You selected: 1 , Command two"

  Scenario: Long press opens a context menu
    When I open "Views" then "Expandable Lists" then "1. Custom Adapter"
    And I long press "People Names"
    Then I see "Sample menu"

  Scenario: Drag and drop one dot onto another
    When I open "Views" then "Drag and Drop"
    And I drag "drag_dot_1" onto "drag_dot_2"
    Then the "drag_result_text" text is "Dropped!"

  Scenario: Switch from the native app into a WebView and back
    When I open "Views" then "WebView"
    Then the app offers a WEBVIEW context
    When I switch to the WEBVIEW context
    Then the web page has a body
    When I switch back to the native app
    Then the current context is "NATIVE_APP"
