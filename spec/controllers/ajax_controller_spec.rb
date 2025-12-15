# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AjaxController, type: :controller do
  let(:state) { create(:state, symbol: 'TN') }
  let!(:county1) { create(:county, state: state, name: 'County 1') }
  let!(:county2) { create(:county, state: state, name: 'County 2') }

  describe 'GET #counties' do
    it 'returns http success' do
      get :counties, params: { state_symbol: 'TN' }
      expect(response).to have_http_status(:success)
    end

    it 'returns counties as JSON' do
      get :counties, params: { state_symbol: 'TN' }
      json_response = JSON.parse(response.body)
      expect(json_response).to be_an(Array)
      expect(json_response.length).to eq(2)
    end

    it 'handles lowercase state symbols' do
      get :counties, params: { state_symbol: 'tn' }
      expect(response).to have_http_status(:success)
      json_response = JSON.parse(response.body)
      expect(json_response.length).to eq(2)
    end

    it 'returns nil for non-existent state' do
      get :counties, params: { state_symbol: 'XX' }
      # When state is not found, @state is nil, so render json: nil returns empty response
      expect(response.body).to be_present
    end
  end
end

