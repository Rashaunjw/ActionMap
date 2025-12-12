# frozen_string_literal: true

Given(/^I have searched for articles with issue "([^"]*)"$/) do |issue|
  # Set up API mocking
  allow(ENV).to receive(:fetch).with('NEWS_API_KEY', anything).and_return('test_key')
  allow(Rails.application.credentials).to receive(:news_api_key).and_return(nil)
  
  mock_client = instance_double(NewsApi::Client)
  mock_articles = [
    { title: 'Article 1', url: 'https://example.com/1', description: 'Description 1' },
    { title: 'Article 2', url: 'https://example.com/2', description: 'Description 2' },
    { title: 'Article 3', url: 'https://example.com/3', description: 'Description 3' },
    { title: 'Article 4', url: 'https://example.com/4', description: 'Description 4' },
    { title: 'Article 5', url: 'https://example.com/5', description: 'Description 5' }
  ]
  allow(NewsApi::Client).to receive(:new).and_return(mock_client)
  allow(mock_client).to receive(:search_articles).with(issue, limit: 5).and_return(mock_articles)
  
  @representative = Representative.find_by(name: 'Gavin Newsom') || create(:representative, name: 'Gavin Newsom')
  visit new_my_news_item_path(@representative)
  select issue, from: 'news_item[issue]'
  click_button 'Search'
end

Given(/^the News API returns no articles$/) do
  allow(ENV).to receive(:fetch).with('NEWS_API_KEY', anything).and_return('test_key')
  allow(Rails.application.credentials).to receive(:news_api_key).and_return(nil)
  
  mock_client = instance_double(NewsApi::Client)
  allow(NewsApi::Client).to receive(:new).and_return(mock_client)
  allow(mock_client).to receive(:search_articles).and_return([])
end

When(/^I select the first article$/) do
  first('input[type="radio"][name="selected_article_index"]').click
end

When(/^I select rating "([^"]*)"$/) do |rating|
  choose "news_item_rating_#{rating}"
end

When(/^I try to submit the form without selecting an article$/) do
  # Don't select an article, just try to submit
  # This will trigger validation
  click_button 'Save'
end

Then(/^I should see a table with articles$/) do
  expect(page).to have_css('table')
  expect(page).to have_css('table tbody tr', minimum: 1)
end

Then(/^I should see radio buttons for article selection$/) do
  expect(page).to have_css('input[type="radio"][name="selected_article_index"]', minimum: 1)
end

Then(/^I should see rating radio buttons$/) do
  (1..5).each do |rating|
    expect(page).to have_field("news_item_rating_#{rating}", type: 'radio')
  end
end

Then(/^I should see the article title$/) do
  expect(page).to have_content('Article')
end

Then(/^I should see the article description$/) do
  expect(page).to have_content('Description')
end

Then(/^I should remain on the search form$/) do
  expect(page).to have_content('Search for News Articles')
end

