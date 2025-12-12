# == Schema Information
#
# Table name: bills
#
#  id               :integer          not null, primary key
#  congress         :integer
#  number           :integer
#  original_chamber :string
#  summary          :text
#  title            :string
#  type             :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
require 'rails_helper'

RSpec.describe Bill, type: :model do
  describe 'validations' do
    it 'is valid with all required attributes' do
      bill = build(:bill, title: 'Test Bill', congress: 118, number: 123, type: 'hr')
      expect(bill).to be_valid
    end

    it 'can be created without optional attributes' do
      bill = build(:bill, title: 'Test Bill', congress: 118, number: 123, type: 'hr', 
                   original_chamber: nil, summary: nil)
      expect(bill).to be_valid
    end
  end

  describe 'uniqueness' do
    it 'allows multiple bills with same congress, number, and type' do
      bill1 = create(:bill, congress: 118, number: 123, type: 'hr')
      bill2 = build(:bill, congress: 118, number: 123, type: 'hr')
      # Note: The current implementation uses find_or_initialize_by, so duplicates are allowed
      # If you want uniqueness, add a unique index or validation
      expect(bill2).to be_valid
    end
  end

  describe 'attributes' do
    let(:bill) { create(:bill, title: 'Test Bill Title', congress: 118, number: 456, 
                        type: 's', original_chamber: 'senate', summary: 'Test summary') }

    it 'has a title' do
      expect(bill.title).to eq('Test Bill Title')
    end

    it 'has a congress number' do
      expect(bill.congress).to eq(118)
    end

    it 'has a bill number' do
      expect(bill.number).to eq(456)
    end

    it 'has a bill type' do
      expect(bill.type).to eq('s')
    end

    it 'has an original chamber' do
      expect(bill.original_chamber).to eq('senate')
    end

    it 'has a summary' do
      expect(bill.summary).to eq('Test summary')
    end
  end
end
