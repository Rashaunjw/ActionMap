# frozen_string_literal: true

require 'rails_helper'

describe BillsController do
  let(:api_key) { 'test_api_key' }
  let(:mock_client) { instance_double(Congress::Client) }
  let(:mock_response) { instance_double(Congress::Response) }

  before do
    allow(ENV).to receive(:fetch).with('CONGRESS_GOV_API_KEY', anything).and_return(api_key)
    allow(Rails.application.credentials).to receive(:congress_gov_api_key).and_return(nil)
    allow(Congress::Client).to receive(:new).with(api_key).and_return(mock_client)
  end

  describe 'GET #index' do
    context 'with no search parameters' do
      it 'returns http success' do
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
        allow(mock_client).to receive(:get).with('/bill', { limit: 50 }).and_return(mock_bills_data)

        get :index
        expect(response).to have_http_status(:success)
      end

      it 'assigns @bills' do
        mock_bills_data = {
          'bills' => [
            {
              'title' => 'Test Bill 1',
              'congress' => 118,
              'number' => 123,
              'type' => 'hr'
            }
          ]
        }
        allow(mock_client).to receive(:get).with('/bill', { limit: 50 }).and_return(mock_bills_data)

        get :index
        expect(assigns(:bills)).to be_an(Array)
        expect(assigns(:bills).length).to eq(1)
      end

      it 'renders the index template' do
        allow(mock_client).to receive(:get).with('/bill', { limit: 50 }).and_return({ 'bills' => [] })
        get :index
        expect(response).to render_template('index')
      end
    end

    context 'with congress and bill type parameters' do
      it 'searches by congress and type' do
        mock_response_obj = instance_double(Congress::Response)
        mock_bills_data = {
          'bills' => [
            {
              'title' => 'Test Bill',
              'congress' => 118,
              'number' => 456,
              'type' => 's'
            }
          ]
        }
        allow(mock_client).to receive(:bills).with(congress: 118, type: 'hr', limit: 50).and_return(mock_response_obj)
        allow(mock_response_obj).to receive(:get).and_return(mock_bills_data)

        get :index, params: { congress: 118, bill_type: 'hr' }
        expect(response).to have_http_status(:success)
      end
    end

    context 'when API returns an error' do
      it 'handles Congress::Error gracefully' do
        allow(mock_client).to receive(:get).and_raise(Congress::Error.new('API error'))
        get :index
        expect(response).to have_http_status(:success)
        expect(flash[:alert]).to be_present
      end

      it 'handles missing API key' do
        allow(Congress::Client).to receive(:new).and_raise(ArgumentError.new('API key is missing'))
        get :index
        expect(response).to have_http_status(:success)
        expect(flash[:alert]).to be_present
      end
    end
  end

  describe 'GET #show' do
    let(:bill) { create(:bill) }

    it 'returns http success' do
      get :show, params: { id: bill.id }
      expect(response).to have_http_status(:success)
    end

    it 'assigns @bill' do
      get :show, params: { id: bill.id }
      expect(assigns(:bill)).to eq(bill)
    end

    it 'renders the show template' do
      get :show, params: { id: bill.id }
      expect(response).to render_template('show')
    end

    it 'redirects if bill not found' do
      get :show, params: { id: 99999 }
      expect(response).to redirect_to(bills_path)
      expect(flash[:alert]).to be_present
    end
  end

  describe 'POST #create' do
    let(:bill_params) do
      {
        congress: 118,
        bill_type: 'hr',
        number: 123,
        title: 'Test Bill',
        original_chamber: 'house'
      }
    end

    context 'with valid parameters' do
      it 'creates a new bill' do
        mock_bill_detail = {
          'title' => 'Test Bill',
          'summary' => { 'text' => 'This is a test bill summary' },
          'latestAction' => { 'text' => 'Introduced' }
        }
        allow(mock_client).to receive(:bill_detail).and_return(mock_bill_detail)

        expect {
          post :create, params: bill_params
        }.to change(Bill, :count).by(1)
      end

      it 'redirects to the bill show page' do
        mock_bill_detail = {
          'title' => 'Test Bill',
          'summary' => { 'text' => 'Test summary' }
        }
        allow(mock_client).to receive(:bill_detail).and_return(mock_bill_detail)

        post :create, params: bill_params
        bill = Bill.last
        expect(response).to redirect_to(bill_path(bill))
      end

      it 'extracts and saves the summary' do
        mock_bill_detail = {
          'title' => 'Test Bill',
          'summary' => { 'text' => 'This is the extracted summary' }
        }
        allow(mock_client).to receive(:bill_detail).and_return(mock_bill_detail)

        post :create, params: bill_params
        bill = Bill.last
        expect(bill.summary).to eq('This is the extracted summary')
      end
    end

    context 'when API returns an error' do
      it 'handles Congress::Error gracefully' do
        allow(mock_client).to receive(:bill_detail).and_raise(Congress::Error.new('API error'))
        post :create, params: bill_params
        expect(response).to redirect_to(bills_path)
        expect(flash[:alert]).to be_present
      end
    end

    context 'with invalid bill data' do
      it 'handles validation errors' do
        mock_bill_detail = { 'title' => 'Test Bill' }
        allow(mock_client).to receive(:bill_detail).and_return(mock_bill_detail)
        allow_any_instance_of(Bill).to receive(:save).and_return(false)
        allow_any_instance_of(Bill).to receive_message_chain(:errors, :full_messages).and_return(['Error message'])

        post :create, params: bill_params
        expect(response).to redirect_to(bills_path)
        expect(flash[:alert]).to be_present
      end
    end
  end
end

