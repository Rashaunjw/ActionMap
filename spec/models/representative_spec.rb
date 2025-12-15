# frozen_string_literal: true

# == Schema Information
#
# Table name: representatives
#
#  id           :integer          not null, primary key
#  address      :string
#  name         :string
#  ocdid        :string
#  party        :string
#  phone_number :string
#  photo_url    :string
#  title        :string
#  website_url  :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
require 'rails_helper'

RSpec.describe Representative, type: :model do
  describe '.find_rep' do
    let(:official_data) do
      {
        'name' => 'John Doe',
        'bio' => {
          'first_name' => 'John',
          'last_name' => 'Doe'
        },
        'type' => 'representative',
        'party' => 'Democrat',
        'photo_url' => 'https://example.com/photo.jpg',
        'govtrack_id' => '400123'
      }
    end

    context 'when a representative with the same ocdid already exists' do
      it 'should not create a duplicate representative' do
        # Create an existing representative with the same ocdid
        existing_rep = Representative.create!(
          name: 'John Doe',
          ocdid: '400123',
          title: 'representative'
        )

        initial_count = Representative.count

        # Try to create the same representative again
        result = Representative.find_rep(official_data, ocdid: '400123', title: 'representative')

        # Should not create a new record
        expect(Representative.count).to eq(initial_count)
        # Should return the existing representative
        expect(result.id).to eq(existing_rep.id)
        expect(result.ocdid).to eq('400123')
      end

      it 'should update the existing representative with new information' do
        # Create an existing representative
        existing_rep = Representative.create!(
          name: 'John Doe',
          ocdid: '400123',
          title: 'representative'
        )

        # Try to create with updated information
        updated_official = official_data.merge('name' => 'John Updated')
        result = Representative.find_rep(updated_official, ocdid: '400123', title: 'senator')

        # Should update the existing record
        existing_rep.reload
        expect(result.id).to eq(existing_rep.id)
        expect(existing_rep.name).to eq('John Updated')
        expect(existing_rep.title).to eq('senator')
      end
    end

    context 'when a representative does not exist' do
      it 'should create a new representative' do
        expect do
          Representative.find_rep(official_data, ocdid: '400123', title: 'representative')
        end.to change(Representative, :count).by(1)
      end

      it 'should return the created representative with correct attributes' do
        result = Representative.find_rep(official_data, ocdid: '400123', title: 'representative')

        expect(result).to be_persisted
        expect(result.name).to eq('John Doe')
        expect(result.ocdid).to eq('400123')
        expect(result.title).to eq('representative')
      end
    end
  end

  describe '.geocodio_search' do
    before do
      allow(ENV).to receive(:fetch).with('GEOCODIO_API_KEY', anything).and_return('test_key')
    end

    it 'calls geocodio with correct parameters' do
      mock_geocodio = instance_double(Geocodio::Gem)
      allow(Geocodio::Gem).to receive(:new).with('test_key').and_return(mock_geocodio)
      expect(mock_geocodio).to receive(:geocode).with('123 Main St', ['cd'])
      
      Representative.geocodio_search('123 Main St')
    end

    it 'raises error when API key is missing' do
      allow(ENV).to receive(:fetch).with('GEOCODIO_API_KEY', anything).and_return(nil)
      allow(Rails.application.credentials).to receive(:geocodio_api_key).and_return(nil)
      
      expect do
        Representative.geocodio_search('123 Main St')
      end.to raise_error(ArgumentError, 'Missing GEOCODIO_API_KEY')
    end
  end

  describe '.civic_api_to_representative_params' do
    let(:rep_info) do
      {
        'results' => [{
          'response' => {
            'results' => [{
              'fields' => {
                'congressional_districts' => [{
                  'current_legislators' => [
                    {
                      'bio' => { 'first_name' => 'John', 'last_name' => 'Doe' },
                      'type' => 'representative',
                      'party' => 'Democrat',
                      'govtrack_id' => '400123',
                      'photo_url' => 'https://example.com/photo.jpg',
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

    it 'converts API response to representatives' do
      result = Representative.civic_api_to_representative_params(rep_info)
      expect(result).to be_an(Array)
      expect(result.length).to eq(1)
      expect(result.first.name).to eq('John Doe')
    end

    it 'creates representatives with correct attributes' do
      result = Representative.civic_api_to_representative_params(rep_info)
      rep = result.first
      expect(rep.title).to eq('representative')
      expect(rep.party).to eq('Democrat')
      expect(rep.ocdid).to eq('400123')
    end
  end

  describe '#update_from_geocodio' do
    let(:representative) { create(:representative) }
    let(:official_data) do
      {
        'type' => 'senator',
        'govtrack_id' => '500456',
        'party' => 'Republican',
        'photo_url' => 'https://example.com/new-photo.jpg',
        'contact' => {
          'phone' => '202-555-9999',
          'website' => 'https://newwebsite.com',
          'street' => '456 New St',
          'city' => 'Washington',
          'state' => 'DC',
          'zip' => '20002'
        }
      }
    end

    it 'updates representative attributes' do
      representative.update_from_geocodio(official_data)
      representative.reload
      expect(representative.title).to eq('senator')
      expect(representative.ocdid).to eq('500456')
      expect(representative.party).to eq('Republican')
      expect(representative.photo_url).to eq('https://example.com/new-photo.jpg')
    end

    it 'updates contact information' do
      representative.update_from_geocodio(official_data)
      representative.reload
      expect(representative.phone_number).to eq('202-555-9999')
      expect(representative.website_url).to eq('https://newwebsite.com')
      expect(representative.address).to include('456 New St')
    end
  end

  describe 'associations' do
    it 'has many news items' do
      representative = create(:representative)
      news_item = create(:news_item, representative: representative)
      expect(representative.news_items).to include(news_item)
    end

    it 'deletes news items when representative is deleted' do
      representative = create(:representative)
      create(:news_item, representative: representative)
      expect do
        representative.destroy
      end.to change(NewsItem, :count).by(-1)
    end
  end
end
