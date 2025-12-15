# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationHelper, type: :helper do
  describe '#auth_provider_path' do
    it 'returns correct path for google provider' do
      expect(helper.auth_provider_path('google')).to eq('/auth/google_oauth2')
    end

    it 'returns correct path for github provider' do
      expect(helper.auth_provider_path('github')).to eq('/auth/github')
    end

    it 'returns correct path for other providers' do
      expect(helper.auth_provider_path('developer')).to eq('/auth/developer')
    end
  end

  describe '#login_enabled?' do
    context 'in development environment' do
      before do
        allow(Rails.env).to receive(:development?).and_return(true)
      end

      it 'returns true for any provider' do
        expect(helper.login_enabled?('google')).to be true
        expect(helper.login_enabled?('github')).to be true
      end
    end

    context 'in production environment' do
      before do
        allow(Rails.env).to receive(:development?).and_return(false)
      end

      context 'when credentials are present' do
        before do
          allow(ENV).to receive(:fetch).with('GOOGLE_CLIENT_ID', anything).and_return('client_id')
          allow(ENV).to receive(:fetch).with('GOOGLE_CLIENT_SECRET', anything).and_return('client_secret')
          allow(Rails.application.credentials).to receive(:[]).and_return(nil)
        end

        it 'returns true' do
          expect(helper.login_enabled?('google')).to be true
        end
      end

      context 'when credentials are missing' do
        before do
          allow(ENV).to receive(:fetch).with('GOOGLE_CLIENT_ID', anything).and_return(nil)
          allow(Rails.application.credentials).to receive(:[]).and_return(nil)
        end

        it 'returns false' do
          expect(helper.login_enabled?('google')).to be false
        end
      end
    end
  end

  describe '.state_ids_by_name' do
    it 'returns a hash mapping state names to ids' do
      state1 = create(:state, name: 'Tennessee', id: 1)
      state2 = create(:state, name: 'Texas', id: 2)

      result = ApplicationHelper.state_ids_by_name

      expect(result).to be_a(Hash)
      expect(result['Tennessee']).to eq(1)
      expect(result['Texas']).to eq(2)
    end
  end

  describe '.state_symbols_by_name' do
    it 'returns a hash mapping state names to symbols' do
      state1 = create(:state, name: 'Tennessee', symbol: 'TN')
      state2 = create(:state, name: 'Texas', symbol: 'TX')

      result = ApplicationHelper.state_symbols_by_name

      expect(result).to be_a(Hash)
      expect(result['Tennessee']).to eq('TN')
      expect(result['Texas']).to eq('TX')
    end
  end

  describe '.nav_items' do
    it 'returns an array of navigation items' do
      items = ApplicationHelper.nav_items

      expect(items).to be_an(Array)
      expect(items.length).to eq(4)
      expect(items.first[:title]).to eq('Home')
    end

    it 'includes all required navigation items' do
      items = ApplicationHelper.nav_items
      titles = items.map { |item| item[:title] }

      expect(titles).to include('Home', 'Events', 'Search', 'Bills')
    end
  end

  describe '.active' do
    it 'returns active class when controller matches' do
      link = Rails.application.routes.url_helpers.root_path
      result = ApplicationHelper.active('map', link)
      expect(result).to eq('bg-primary-active')
    end

    it 'returns empty string when controller does not match' do
      link = Rails.application.routes.url_helpers.events_path
      result = ApplicationHelper.active('map', link)
      expect(result).to eq('')
    end
  end

  describe '#nav_link' do
    it 'creates a link with correct attributes' do
      link = helper.nav_link('Home', '/', true)
      expect(link).to include('Home')
      expect(link).to include('aria-current="page"')
      expect(link).to include('nav-link')
    end

    it 'includes visually-hidden text for current page' do
      link = helper.nav_link('Home', '/', true)
      expect(link).to include('(current)')
    end

    it 'does not include aria-current when not current' do
      link = helper.nav_link('Home', '/', false)
      expect(link).not_to include('aria-current="page"')
    end
  end
end

