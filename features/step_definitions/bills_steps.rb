# frozen_string_literal: true

Given(/^I am on the bills page$/) do
  # Set up API mocking for the bills page
  allow(ENV).to receive(:fetch).with('CONGRESS_GOV_API_KEY', anything).and_return('test_key')
  allow(Rails.application.credentials).to receive(:congress_gov_api_key).and_return(nil)
  
  mock_client = instance_double(Congress::Client)
  mock_bills_data = {
    'bills' => [
      {
        'title' => 'Test Bill 1',
        'congress' => 118,
        'number' => 123,
        'type' => 'hr',
        'originChamber' => 'house',
        'latestAction' => {
          'text' => 'Introduced',
          'actionDate' => '2024-01-15'
        }
      }
    ],
    'pagination' => { 'count' => 1 }
  }
  allow(Congress::Client).to receive(:new).and_return(mock_client)
  allow(mock_client).to receive(:get).and_return(mock_bills_data)
  
  visit bills_path
end

Given(/^there are bills displayed$/) do
  # Mock the API response to return bills
  allow(ENV).to receive(:fetch).with('CONGRESS_GOV_API_KEY', anything).and_return('test_key')
  allow(Rails.application.credentials).to receive(:congress_gov_api_key).and_return(nil)
  
  mock_client = instance_double(Congress::Client)
  mock_bills_data = {
    'bills' => [
      {
        'title' => 'Test Bill 1',
        'congress' => 118,
        'number' => 123,
        'type' => 'hr',
        'originChamber' => 'house',
        'latestAction' => {
          'text' => 'Introduced',
          'actionDate' => '2024-01-15'
        }
      },
      {
        'title' => 'Test Bill 2',
        'congress' => 118,
        'number' => 456,
        'type' => 's',
        'originChamber' => 'senate',
        'latestAction' => {
          'text' => 'Passed',
          'actionDate' => '2024-02-20'
        }
      }
    ],
    'pagination' => { 'count' => 2 }
  }
  allow(Congress::Client).to receive(:new).and_return(mock_client)
  allow(mock_client).to receive(:get).and_return(mock_bills_data)
  allow(mock_client).to receive(:bill_detail).and_return({
    'title' => 'Test Bill 1',
    'summary' => { 'text' => 'Test summary' }
  })
  visit bills_path
  click_button 'Search'
end

Given(/^I have saved a bill$/) do
  @bill = create(:bill, title: 'Test Saved Bill', congress: 118, number: 123, type: 'hr')
end

When(/^I visit the bill show page$/) do
  visit bill_path(@bill)
end

Then(/^I should see a search form$/) do
  expect(page).to have_field('Congress Number')
  expect(page).to have_field('Bill Type')
  expect(page).to have_button('Search')
end

Then(/^I should see a table of bills$/) do
  expect(page).to have_css('table#bills')
  expect(page).to have_css('table#bills tbody tr', minimum: 1)
end

When(/^I click the first "Save" button$/) do
  # Mock the API call for bill detail
  allow(ENV).to receive(:fetch).with('CONGRESS_GOV_API_KEY', anything).and_return('test_key')
  allow(Rails.application.credentials).to receive(:congress_gov_api_key).and_return(nil)
  
  mock_client = instance_double(Congress::Client)
  mock_bill_detail = {
    'title' => 'Test Bill 1',
    'summary' => { 'text' => 'This is a test bill summary' },
    'latestAction' => { 'text' => 'Introduced' }
  }
  allow(Congress::Client).to receive(:new).and_return(mock_client)
  allow(mock_client).to receive(:bill_detail).and_return(mock_bill_detail)
  
  # Find and click the first Save button
  first('input[type="submit"][value="Save"]').click
end

Then(/^I should see the bill details$/) do
  expect(page).to have_content(@bill.title || 'Test Bill')
  expect(page).to have_content(@bill.congress.to_s)
end

Then(/^I should see the bill title$/) do
  expect(page).to have_content(@bill.title)
end

Then(/^I should see the bill number$/) do
  expect(page).to have_content(@bill.number.to_s)
end

Then(/^I should see the congress number$/) do
  expect(page).to have_content(@bill.congress.to_s)
end

