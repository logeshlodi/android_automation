@home_screen
Feature: Test for Home screen functionality

  Background:
    Given I land on home screen

  @default
  Scenario: Default value on Home screen is Foot and Centimeter

    Then Left Unit picker value should be "Foot"
    And Right Unit picker value should be "Centimeter"

  Scenario: Show All button is disabled at launch and enabled after typing
    Then Show All button should be disabled
    When I type "1" on application keyboard
    Then Show All button should be enabled

  @conversions
  Scenario Outline: Verify default conversion
    When I type "<target>" on application keyboard
    Then I should see result as "<result>"
    Examples:
      | target | result     |
      | 1      | 30.48      |
      | 2      | 60.96      |
      | 3      | 91.44      |
      | 9      | 274.32     |
      | 1011   | 30 815.28  |


  Scenario: User able to add current conversion to Favorites list
    Then I press Add to Favorites icon
    When I press on Menu icon
    Then I press on Favorite conversions
    And I verify "Length" added to Favorite conversions list
  # Was tagged @wip and never ran in CI. On the emulator, Enter closed the search without opening
  # a conversion, so the scenario now taps the matching search result, as a user would.
  Scenario: User able to search by existing Conversion type
    Then I press on search icon
    Then I type "Temperature" in search field
    And I pick "Temperature" from the search results
    Then I see "Temperature" as a current unit converter
    Then Left Unit picker value should be "Celsius"
    And Right Unit picker value should be "Fahrenheit"


  Scenario Outline: User able to select values from unit pickers
    Then I select "<value>" from the left unit picker
    When I type "<target>" on application keyboard
    Then I should see result as "<result>"
    Examples:
      | value     | target | result  |
      | Inch      | 1      | 2.54    |
      | Link      | 1      | 20.1168 |

  Scenario: User able to convert values
    When I press on Menu icon
    Then I select "Volume" from menu
    Then I select "Cup" from the right unit picker
    When I type "1" on application keyboard
    Then I should see result as "15.1416"


  Scenario: User able to switch values
    Then Left Unit picker value should be "Foot"
    And Right Unit picker value should be "Centimeter"
    When I press on unit switch button
    Then Left Unit picker value should be "Centimeter"
    And Right Unit picker value should be "Foot"


  Scenario: User able to cleanup conversion history
    When I press on Menu icon
    Then I select "History" from menu
    Then I see "History" as a current unit converter
    Then I should see text "No history right now"
    Then I press on Menu icon
    Then I select "Length" from menu
    Then I type "1" on application keyboard
    Then I press on Menu icon
    Then I select "History" from menu
    And I verify that 1st result in history is "Length"
    When I press delete from history at 1st row
    Then I should see text "No history right now"

