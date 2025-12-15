# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Bills', type: :request do
  let(:api_key) { 'test_api_key' }
  let(:mock_client) { instance_double(Congress::Client) }

  before do
    # Disable CSRF protection for request specs
    allow_any_instance_of(ActionController::Base).to receive(:protect_against_forgery?).and_return(false)
    
    allow(ENV).to receive(:fetch).with('CONGRESS_GOV_API_KEY', anything).and_return(api_key)
    allow(Rails.application.credentials).to receive(:congress_gov_api_key).and_return(nil)
    allow(Congress::Client).to receive(:new).with(api_key).and_return(mock_client)
  end

  describe 'GET /bills' do
    it 'returns http success' do
      allow(mock_client).to receive(:get).with('/bill', { limit: 50 }).and_return({ 'bills' => [] })
      get '/bills'
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET /bills/:id' do
    let(:bill) { create(:bill) }

    it 'returns http success' do
      get "/bills/#{bill.id}"
      expect(response).to have_http_status(:success)
    end
  end

  describe 'POST /bills' do
    it 'creates a bill and redirects' do
      mock_bill_detail = {
        'title' => 'Test Bill',
        'summary' => { 'text' => 'Test summary' },
        'originChamber' => 'house'
      }
      # bill_detail returns the result of .get directly
      allow(mock_client).to receive(:bill_detail).and_return(mock_bill_detail)

      post '/bills', params: {
        congress: 118,
        bill_type: 'hr',
        number: 123,
        title: 'Test Bill',
        original_chamber: 'house'
      }
      expect(response).to have_http_status(:redirect)
    end
  end
end
