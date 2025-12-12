Feature: Bills
  As a user
  I want to search for and save bills from Congress.gov
  So that I can track legislation

  Background:
    Given I am on the bills page

  Scenario: Viewing the bills index page
    Then I should see "Bills"
    And I should see "Search Bills"
    And I should see a search form

  Scenario: Searching for bills with no parameters
    When I click "Search"
    Then I should see a table of bills
    And I should see "Showing" and "results"

  Scenario: Searching for bills by congress and type
    When I fill in "Congress Number" with "118"
    And I select "House Resolution" from "Bill Type"
    And I click "Search"
    Then I should see a table of bills

  Scenario: Saving a bill
    Given there are bills displayed
    When I click the first "Save" button
    Then I should be redirected to the bill show page
    And I should see the bill details
    And I should see "Bill was successfully saved"

  Scenario: Viewing a saved bill
    Given I have saved a bill
    When I visit the bill show page
    Then I should see the bill title
    And I should see the bill number
    And I should see the congress number
    And I should see "Back to Bills"

  Scenario: Navigating back from bill show page
    Given I have saved a bill
    When I visit the bill show page
    And I click "Back to Bills"
    Then I should be on the bills page

