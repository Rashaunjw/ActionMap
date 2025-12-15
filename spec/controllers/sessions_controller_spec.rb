# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SessionsController, type: :controller do
  describe 'GET #new' do
    it 'returns http success' do
      get :new
      expect(response).to have_http_status(:success)
    end

    it 'renders the new template' do
      get :new
      expect(response).to render_template(:new)
    end
  end

  describe 'POST #create' do
    let(:user_info) do
      {
        'provider' => 'developer',
        'uid' => '12345',
        'info' => {
          'first_name' => 'Test',
          'last_name' => 'User',
          'email' => 'test@example.com'
        }
      }
    end

    before do
      request.env['omniauth.auth'] = user_info
    end

    context 'with developer provider in development' do
      before do
        allow(Rails.env).to receive(:development?).and_return(true)
      end

      it 'creates a new user' do
        expect do
          post :create, params: { provider: 'developer' }
        end.to change(User, :count).by(1)
      end

      it 'sets session user_id' do
        post :create, params: { provider: 'developer' }
        expect(session[:user_id]).to be_present
      end

      it 'redirects to root' do
        post :create, params: { provider: 'developer' }
        expect(response).to redirect_to(root_url)
      end
    end

    context 'with github provider' do
      let(:github_user_info) do
        {
          'provider' => 'github',
          'uid' => '67890',
          'info' => {
            'name' => 'GitHub User',
            'email' => 'github@example.com'
          }
        }
      end

      before do
        request.env['omniauth.auth'] = github_user_info
      end

      it 'creates a new github user' do
        expect do
          post :create, params: { provider: 'github' }
        end.to change(User, :count).by(1)
      end

      it 'splits name into first and last name' do
        post :create, params: { provider: 'github' }
        user = User.last
        expect(user.first_name).to eq('GitHub')
        expect(user.last_name).to eq('User')
      end
    end

    context 'with google provider' do
      let(:google_user_info) do
        {
          'provider' => 'google_oauth2',
          'uid' => '11111',
          'info' => {
            'first_name' => 'Google',
            'last_name' => 'User',
            'email' => 'google@example.com'
          }
        }
      end

      before do
        request.env['omniauth.auth'] = google_user_info
      end

      it 'creates a new google user' do
        expect do
          post :create, params: { provider: 'google' }
        end.to change(User, :count).by(1)
      end
    end

    context 'when user already exists' do
      let!(:existing_user) do
        create(:user, uid: '12345', provider: :developer)
      end

      before do
        allow(Rails.env).to receive(:development?).and_return(true)
      end

      it 'does not create a duplicate user' do
        expect do
          post :create, params: { provider: 'developer' }
        end.not_to change(User, :count)
      end

      it 'uses existing user' do
        post :create, params: { provider: 'developer' }
        expect(session[:user_id]).to eq(existing_user.id)
      end
    end
  end

  describe 'DELETE #destroy' do
    before do
      session[:user_id] = 123
    end

    it 'clears the session' do
      delete :destroy
      expect(session[:user_id]).to be_nil
    end

    it 'redirects to root with notice' do
      delete :destroy
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq('You have successfully logged out.')
    end
  end

  describe 'GET #omniauth_failure' do
    it 'redirects to root with alert' do
      get :omniauth_failure, params: { message: 'test error' }
      expect(response).to redirect_to(root_url)
      expect(flash[:alert]).to include('Login failed unexpectedly')
    end
  end
end

