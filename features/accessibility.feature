Feature: Accessibility
    So that all users can use our app, and we do not get sued,
    all pages should meet full accessibility standards.

# Accessibility Testing Relies on a Gem Called 'axe'
# axe uses JavaScript to audit pages for compliance with web standards.
# See https://github.com/dequelabs/axe-core-gems/blob/develop/packages/axe-core-cucumber/README.md

## These tests are excluded by default when running cucumber (see config/cucumber.yml)
#  Run cucumber -p a11y to run the 'a11y' profile

@a11y
Scenario: The Homepage
    Given I am on the homepage
    Then the page should be axe clean

@a11y
Scenario: The Login Page
    Given I am on the login page
    # e.g. enable steps like this for debugging.
    # Then show me the page
    Then the page should be axe clean

@a11y
Scenario: The Representatives Page
    Given I am on the representatives page
    Then the page should be axe clean

## CHIPS 10.5 -- add iteration 1/2 additional pages here.
## You may want to set up conditions like searching for data, etc.

## CS169: Add the first page here.
# Be sure to tag the Scenario with @a11y
@a11y
Scenario: State map page is accessible
  Given I am on the state page for "TN"
  Then the page should be axe clean

## CS169: Add the second page here.
@a11y
Scenario: Representative profile page is accessible
  Given I am on the representatives page
  And there is at least one representative
  When I visit the first representative's profile page
  Then the page should be axe clean

## CS169: Add the third page here.
@a11y
Scenario: Bills index page is accessible
  Given I am on the bills page
  Then the page should be axe clean

## CS169: Add the fourth page here.
@a11y
Scenario: Bill show page is accessible
  Given I have saved a bill
  When I visit the bill show page
  Then the page should be axe clean

## News API Pages
@a11y
Scenario: News article search page is accessible
  Given I am logged in
  And I am on the representative page for "Gavin Newsom"
  When I click "Add News Article"
  Then the page should be axe clean

@a11y
Scenario: News article results page is accessible
  Given I am logged in
  And I have searched for articles with issue "Immigration"
  Then the page should be axe clean
