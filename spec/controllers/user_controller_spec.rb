# frozen_string_literal: true

require 'rails_helper'

RSpec.describe UserController, type: :controller do
  let(:user) { create(:user) }

  before do
    allow(controller).to receive(:current_user).and_return(user)
    allow(controller).to receive(:require_login!).and_return(true)
  end

  describe 'GET #profile' do
    it 'returns http success' do
      get :profile
      expect(response).to have_http_status(:success)
    end

    it 'assigns current user' do
      get :profile
      expect(assigns(:user)).to eq(user)
    end

    it 'requires login' do
      allow(controller).to receive(:require_login!).and_call_original
      allow(controller).to receive(:current_user).and_return(nil)
      get :profile
      expect(response).to redirect_to(login_path)
    end
  end
end

