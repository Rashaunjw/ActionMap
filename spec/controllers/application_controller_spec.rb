# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationController, type: :controller do
  controller do
    def index
      render plain: 'OK'
    end
  end

  describe '#current_user' do
    let(:user) { create(:user) }

    context 'when user is in session' do
      before do
        session[:user_id] = user.id
      end

      it 'returns the current user' do
        get :index
        expect(controller.current_user).to eq(user)
      end
    end

    context 'when no user in session' do
      it 'returns nil' do
        get :index
        expect(controller.current_user).to be_nil
      end
    end
  end

  describe '#require_login!' do
    context 'when user is logged in' do
      let(:user) { create(:user) }

      before do
        session[:user_id] = user.id
      end

      it 'does not redirect' do
        get :index
        expect(response).to have_http_status(:success)
      end
    end

    context 'when user is not logged in' do
      before do
        # Remove any existing before_action to avoid conflicts
        controller.class.skip_before_action :require_login!, raise: false
        controller.class.before_action :require_login!, only: [:index]
      end

      it 'redirects to login page' do
        get :index
        expect(response).to redirect_to(login_url)
      end

      it 'sets flash notice' do
        get :index
        expect(flash[:notice]).to eq('Please login before continuing.')
      end

      it 'stores destination URL' do
        get :index
        expect(session[:destination_after_login]).to be_present
      end
    end
  end
end

