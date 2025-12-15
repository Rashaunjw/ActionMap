# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RepresentativesController, type: :controller do
  describe 'GET #index' do
    it 'returns http success' do
      get :index
      expect(response).to have_http_status(:success)
    end

    it 'assigns all representatives' do
      rep1 = create(:representative, name: 'John Doe')
      rep2 = create(:representative, name: 'Jane Smith')
      
      get :index
      
      expect(assigns(:representatives)).to match_array([rep1, rep2])
    end

    it 'renders the index template' do
      get :index
      expect(response).to render_template(:index)
    end
  end

  describe 'GET #show' do
    let(:representative) { create(:representative, name: 'John Doe') }

    context 'with valid id' do
      it 'returns http success' do
        get :show, params: { id: representative.id }
        expect(response).to have_http_status(:success)
      end

      it 'assigns the requested representative' do
        get :show, params: { id: representative.id }
        expect(assigns(:representative)).to eq(representative)
      end

      it 'renders the show template' do
        get :show, params: { id: representative.id }
        expect(response).to render_template(:show)
      end
    end

    context 'with invalid id' do
      it 'raises ActiveRecord::RecordNotFound' do
        expect do
          get :show, params: { id: 99999 }
        end.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end

