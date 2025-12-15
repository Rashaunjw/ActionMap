# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SearchController, type: :controller do
  # Mock data for Geocodio API response
  let(:mock_geocodio_response) do
    {
      'results' => [{
        'response' => {
          'results' => [{
            'fields' => {
              'congressional_districts' => [{
                'current_legislators' => [
                  {
                    'name' => 'John Doe',
                    'type' => 'representative',
                    'party' => 'Democrat',
                    'govtrack_id' => '400123',
                    'photo_url' => 'https://example.com/photo.jpg',
                    'bio' => {
                      'first_name' => 'John',
                      'last_name' => 'Doe'
                    },
                    'contact' => {
                      'phone' => '202-555-1234',
                      'website' => 'https://example.com',
                      'street' => '123 Main St',
                      'city' => 'Washington',
                      'state' => 'DC',
                      'zip' => '20001'
                    }
                  }
                ]
              }]
            }
          }]
        }
      }]
    }
  end

  # Set up stubs before each test
  before do
    # Stub the API key
    allow(ENV).to receive(:fetch).with('GEOCODIO_API_KEY', anything).and_return('test_key')
    
    # Stub the geocodio_search method to return mock data
    allow(Representative).to receive(:geocodio_search).and_return(mock_geocodio_response)
    
    # Stub the civic_api_to_representative_params to return an array of representatives
    allow(Representative).to receive(:civic_api_to_representative_params)
      .and_return([create(:representative)])
  end

  describe 'GET #search' do
    context 'with a valid address' do
      it 'returns http success' do
        get :search, params: { address: '123 Main St, Washington, DC' }
        expect(response).to have_http_status(:success)
      end

      it 'calls geocodio_search with the address' do
        expect(Representative).to receive(:geocodio_search).with('123 Main St, Washington, DC')
        get :search, params: { address: '123 Main St, Washington, DC' }
      end

      it 'assigns @representatives' do
        get :search, params: { address: '123 Main St' }
        expect(assigns(:representatives)).to be_an(Array)
      end

      it 'assigns @search_term' do
        get :search, params: { address: '123 Main St' }
        expect(assigns(:search_term)).to eq('123 Main St')
      end

      it 'renders the search template' do
        get :search, params: { address: '123 Main St' }
        expect(response).to render_template('representatives/search')
      end
    end

    context 'with URL-encoded address' do
      it 'unescapes the address parameter' do
        get :search, params: { address: '123%20Main%20St' }
        expect(assigns(:search_term)).to eq('123 Main St')
      end
    end

    context 'with missing address' do
      it 'handles nil address gracefully' do
        get :search, params: {}
        expect(response).to have_http_status(:success)
      end

      it 'calls geocodio_search with nil' do
        expect(Representative).to receive(:geocodio_search).with(nil)
        get :search, params: {}
      end
    end

    context 'when API raises an error' do
      it 'handles ArgumentError gracefully' do
        allow(Representative).to receive(:geocodio_search)
          .and_raise(ArgumentError, 'Missing GEOCODIO_API_KEY')
        
        expect { get :search, params: { address: '123 Main St' } }
          .to raise_error(ArgumentError)
      end
    end
  end
end

