Feature: News API Search
  As a logged-in user
  I want to search for news articles using the News API
  So that I can select and rate articles for representatives

  Background:
    Given I am logged in
    And I am on the representative page for "Gavin Newsom"
    And I click "Add News Article"

  Scenario: Viewing the news article search form
    Then I should see "Search for News Articles"
    And I should see a "Representative" dropdown
    And I should see an "Issue" dropdown
    And I should see a "Search" button

  Scenario: Searching for articles with valid parameters
    When I select "Immigration" from "Issue"
    And I click "Search"
    Then I should see "Select a News Article"
    And I should see "Found" and "articles for issue"
    And I should see a table with articles
    And I should see radio buttons for article selection
    And I should see rating radio buttons

  Scenario: Searching without selecting an issue
    When I click "Search"
    Then I should see an error message
    And I should remain on the search form

  Scenario: Selecting and saving an article
    Given I have searched for articles with issue "Immigration"
    When I select the first article
    And I select rating "5"
    And I click "Save"
    Then I should be redirected to the news item show page
    And I should see "News item was successfully created"
    And I should see the article title
    And I should see the article description

  Scenario: Saving without selecting an article
    Given I have searched for articles with issue "Immigration"
    When I select rating "5"
    And I try to submit the form without selecting an article
    Then I should see an error message

  Scenario: No articles found
    Given the News API returns no articles
    When I select "Climate Change" from "Issue"
    And I click "Search"
    Then I should see "No articles found"
    And I should see a "Back to Search" button

