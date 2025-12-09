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
end
