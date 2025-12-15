# frozen_string_literal: true

require 'rails_helper'

RSpec.describe EventsController, type: :controller do
  let(:state) { create(:state, symbol: 'TN') }
  let(:county) { create(:county, state: state) }
  let(:event) { create(:event, county: county) }

  describe 'GET #index' do
    context 'without filters' do
      it 'returns http success' do
        get :index
        expect(response).to have_http_status(:success)
      end

      it 'assigns all events' do
        event1 = create(:event)
        event2 = create(:event)
        get :index
        expect(assigns(:events)).to match_array([event1, event2])
      end
    end

    context 'with state-only filter' do
      it 'filters events by state' do
        event1 = create(:event, county: county)
        other_state = create(:state, symbol: 'TX')
        other_county = create(:county, state: other_state)
        event2 = create(:event, county: other_county)

        get :index, params: { 'filter-by' => 'state-only', 'state' => 'TN' }

        expect(assigns(:events)).to include(event1)
        expect(assigns(:events)).not_to include(event2)
      end
    end

    context 'with county filter' do
      it 'filters events by county' do
        event1 = create(:event, county: county)
        other_county = create(:county, state: state)
        event2 = create(:event, county: other_county)

        get :index, params: {
          'filter-by' => 'county',
          'state' => 'TN',
          'county' => county.fips_code
        }

        expect(assigns(:events)).to include(event1)
        expect(assigns(:events)).not_to include(event2)
      end
    end
  end

  describe 'GET #show' do
    it 'returns http success' do
      get :show, params: { id: event.id }
      expect(response).to have_http_status(:success)
    end

    it 'assigns the requested event' do
      get :show, params: { id: event.id }
      expect(assigns(:event)).to eq(event)
    end

    it 'raises error if event not found' do
      expect do
        get :show, params: { id: 99999 }
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end

