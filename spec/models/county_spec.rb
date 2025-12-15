# frozen_string_literal: true

require 'rails_helper'

RSpec.describe County, type: :model do
  let(:state) { create(:state) }
  let(:county) { create(:county, state: state, fips_code: 1) }

  describe 'associations' do
    it 'belongs to a state' do
      expect(county.state).to eq(state)
    end
  end

  describe '#std_fips_code' do
    it 'returns zero-padded FIPS code' do
      expect(county.std_fips_code).to eq('001')
    end

    it 'handles multi-digit FIPS codes' do
      county2 = create(:county, state: state, fips_code: 123)
      expect(county2.std_fips_code).to eq('123')
    end

    it 'pads single digit codes' do
      county3 = create(:county, state: state, fips_code: 5)
      expect(county3.std_fips_code).to eq('005')
    end
  end

  describe 'validations' do
    it 'requires a name' do
      county = County.new(state: state, fips_code: 1)
      expect(county).not_to be_valid
      expect(county.errors[:name]).to be_present
    end

    it 'requires a state' do
      county = County.new(name: 'Test County', fips_code: 1)
      expect(county).not_to be_valid
      expect(county.errors[:state]).to be_present
    end

    it 'requires a fips_code' do
      county = County.new(name: 'Test County', state: state)
      expect(county).not_to be_valid
      expect(county.errors[:fips_code]).to be_present
    end
  end
end

