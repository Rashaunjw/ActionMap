# frozen_string_literal: true

require 'rails_helper'

RSpec.describe NewsItemsController, type: :controller do
  let(:representative) { create(:representative) }
  let(:news_item) { create(:news_item, representative: representative) }
  let(:user) { create(:user) }

  describe 'GET #index' do
    before do
      allow(controller).to receive(:current_user).and_return(user)
    end

    it 'returns http success' do
      get :index, params: { representative_id: representative.id }
      expect(response).to have_http_status(:success)
    end

    it 'assigns news items for the representative' do
      news_item1 = create(:news_item, representative: representative)
      news_item2 = create(:news_item, representative: representative)
      other_rep = create(:representative)
      news_item3 = create(:news_item, representative: other_rep)

      get :index, params: { representative_id: representative.id }

      expect(assigns(:news_items)).to include(news_item1, news_item2)
      expect(assigns(:news_items)).not_to include(news_item3)
    end

    it 'assigns current user id' do
      get :index, params: { representative_id: representative.id }
      expect(assigns(:curr_user_id)).to eq(user.id)
    end

    it 'handles nil current_user' do
      allow(controller).to receive(:current_user).and_return(nil)
      get :index, params: { representative_id: representative.id }
      expect(assigns(:curr_user_id)).to be_nil
    end
  end

  describe 'GET #show' do
    it 'returns http success' do
      get :show, params: { representative_id: representative.id, id: news_item.id }
      expect(response).to have_http_status(:success)
    end

    it 'assigns the requested news item' do
      get :show, params: { representative_id: representative.id, id: news_item.id }
      expect(assigns(:news_item)).to eq(news_item)
    end

    it 'assigns the representative' do
      get :show, params: { representative_id: representative.id, id: news_item.id }
      expect(assigns(:representative)).to eq(representative)
    end
  end
end

