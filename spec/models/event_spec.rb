# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Event, type: :model do
  let(:state) { create(:state) }
  let(:county) { create(:county, state: state) }

  describe 'associations' do
    it 'belongs to a county' do
      event = create(:event)
      expect(event.county).to be_a(County)
    end
  end

  describe 'validations' do
    it 'requires a name at the database level' do
      event = Event.new(county: county, start_time: 1.day.from_now, end_time: 2.days.from_now)
      expect { event.save(validate: false) }.to raise_error(ActiveRecord::NotNullViolation)
    end

    it 'requires a county' do
      event = Event.new(name: 'Test Event', start_time: 1.day.from_now, end_time: 2.days.from_now)
      expect(event).not_to be_valid
      expect(event.errors[:county]).to be_present
    end

    it 'requires start_time' do
      event = Event.new(name: 'Test Event', county: county, end_time: 2.days.from_now)
      expect(event).not_to be_valid
      expect(event.errors[:start_time]).to be_present
    end

    it 'requires end_time' do
      event = Event.new(name: 'Test Event', county: county, start_time: 1.day.from_now)
      expect(event).not_to be_valid
      expect(event.errors[:end_time]).to be_present
    end

    it 'validates start_time is after today' do
      event = Event.new(
        name: 'Test Event',
        county: county,
        start_time: 1.day.ago,
        end_time: 1.day.from_now
      )
      expect(event).not_to be_valid
      expect(event.errors[:start_time]).to be_present
    end

    it 'validates end_time is after start_time' do
      event = Event.new(
        name: 'Test Event',
        county: county,
        start_time: 2.days.from_now,
        end_time: 1.day.from_now
      )
      expect(event).not_to be_valid
      expect(event.errors[:end_time]).to be_present
    end
  end

  describe '#state' do
    it 'delegates to county' do
      event = create(:event, county: county)
      expect(event.state).to eq(state)
    end
  end

  describe '#county_names_by_id' do
    it 'returns county names by id' do
      event = create(:event, county: county)
      result = event.county_names_by_id
      expect(result).to be_a(Hash)
      expect(result[county.name]).to eq(county.id)
    end
  end
end

