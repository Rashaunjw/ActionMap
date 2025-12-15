# frozen_string_literal: true

require 'rails_helper'

RSpec.describe MyEventsController, type: :controller do
  let(:user) { create(:user) }
  let(:state) { create(:state) }
  let(:county) { create(:county, state: state) }
  let(:event) { create(:event, county: county) }

  before do
    allow(controller).to receive(:current_user).and_return(user)
    allow(controller).to receive(:require_login!).and_return(true)
  end

  describe 'GET #new' do
    it 'returns http success' do
      get :new
      expect(response).to have_http_status(:success)
    end

    it 'assigns a new event' do
      get :new
      expect(assigns(:event)).to be_a_new(Event)
    end
  end

  describe 'GET #edit' do
    it 'returns http success' do
      get :edit, params: { id: event.id }
      expect(response).to have_http_status(:success)
    end

    it 'assigns the requested event' do
      get :edit, params: { id: event.id }
      expect(assigns(:event)).to eq(event)
    end
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      let(:valid_params) do
        {
          event: {
            name: 'Test Event',
            county_id: county.id,
            description: 'Test description',
            start_time: 1.day.from_now,
            end_time: 2.days.from_now
          }
        }
      end

      it 'creates a new event' do
        expect do
          post :create, params: valid_params
        end.to change(Event, :count).by(1)
      end

      it 'redirects to events path with notice' do
        post :create, params: valid_params
        expect(response).to redirect_to(events_path)
        expect(flash[:notice]).to eq('Event was successfully created.')
      end
    end

    context 'with invalid parameters' do
      let(:invalid_params) do
        {
          event: {
            name: '',
            county_id: county.id
          }
        }
      end

      it 'does not create an event' do
        expect do
          post :create, params: invalid_params
        end.not_to change(Event, :count)
      end

      it 'renders new template' do
        post :create, params: invalid_params
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'PATCH #update' do
    context 'with valid parameters' do
      it 'updates the event' do
        patch :update, params: {
          id: event.id,
          event: { name: 'Updated Event Name' }
        }
        event.reload
        expect(event.name).to eq('Updated Event Name')
      end

      it 'redirects to events path with notice' do
        patch :update, params: {
          id: event.id,
          event: { name: 'Updated Event' }
        }
        expect(response).to redirect_to(events_path)
        expect(flash[:notice]).to eq('Event was successfully updated.')
      end
    end

    context 'with invalid parameters' do
      it 'renders edit template' do
        patch :update, params: {
          id: event.id,
          event: { name: '' }
        }
        expect(response).to render_template(:edit)
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the event' do
      event_to_destroy = create(:event, county: county)
      expect do
        delete :destroy, params: { id: event_to_destroy.id }
      end.to change(Event, :count).by(-1)
    end

    it 'redirects to events path with notice' do
      delete :destroy, params: { id: event.id }
      expect(response).to redirect_to(events_url)
      expect(flash[:notice]).to eq('Event was successfully destroyed.')
    end
  end
end

