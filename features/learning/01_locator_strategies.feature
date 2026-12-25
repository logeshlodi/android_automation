@learning @locators
Feature: Locator strategies
  The same app, found five different ways. Prefer id or accessibility id; reach for
  uiautomator or xpath only when nothing stable exists.

  Note: the id strategy adds the app package for you; inside a UiSelector you write the full
  resource id (package:id/name).

  Background:
    Given I land on home screen

  Scenario Outline: Find "<element>" by <strategy>
    Then I can find the <element> by <strategy> "<value>"

    Examples:
      | element          | strategy         | value                                                     |
      | unit pickers     | id               | select_unit_spinner                                       |
      | menu icon        | accessibility id | Open navigation drawer                                    |
      | key 7            | xpath            | //android.widget.Button[@text='7']                        |
      | Show All button  | uiautomator      | new UiSelector().resourceId("com.ba.universalconverter:id/btn_show_all").text("SHOW ALL") |
      | keypad buttons   | class name       | android.widget.Button                                     |
