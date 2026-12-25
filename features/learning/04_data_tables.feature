@learning @data_tables
Feature: Data tables
  A Scenario Outline repeats the whole scenario per row (and restarts the app each time).
  A data table passes all rows to one step, which loops over them in a single session.

  Scenario: Several Foot to Centimeter conversions in one session
    Given the converter is open
    Then these Foot values convert to Centimeter:
      | foot | centimeter |
      | 1    | 30.48      |
      | 2    | 60.96      |
      | 10   | 304.8      |
