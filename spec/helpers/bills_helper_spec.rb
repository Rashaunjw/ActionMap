# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BillsHelper, type: :helper do
  describe '#format_bill_number' do
    context 'with a Bill model' do
      let(:bill) { create(:bill, type: 'hr', number: 123) }

      it 'formats HR bills correctly' do
        expect(helper.format_bill_number(bill)).to eq('HR 123')
      end

      it 'formats S bills correctly' do
        bill.type = 's'
        bill.number = 456
        expect(helper.format_bill_number(bill)).to eq('SR 456')
      end
    end

    context 'with a hash' do
      it 'formats HR bills correctly' do
        bill_hash = { 'type' => 'hr', 'number' => 123 }
        expect(helper.format_bill_number(bill_hash)).to eq('HR 123')
      end

      it 'formats S bills correctly' do
        bill_hash = { 'type' => 's', 'number' => 456 }
        expect(helper.format_bill_number(bill_hash)).to eq('SR 456')
      end
    end
  end

  describe '#bill_type_to_shorthand' do
    it 'converts hr to HR' do
      expect(helper.bill_type_to_shorthand('hr')).to eq('HR')
    end

    it 'converts s to SR' do
      expect(helper.bill_type_to_shorthand('s')).to eq('SR')
    end

    it 'converts hres to HRes' do
      expect(helper.bill_type_to_shorthand('hres')).to eq('HRes')
    end

    it 'handles unknown types' do
      expect(helper.bill_type_to_shorthand('unknown')).to eq('UNKNOWN')
    end
  end

  describe '#format_chamber' do
    context 'with a Bill model' do
      let(:bill) { create(:bill, original_chamber: 'house') }

      it 'formats chamber correctly' do
        expect(helper.format_chamber(bill)).to eq('House')
      end
    end

    context 'with a hash' do
      it 'formats originChamber' do
        bill_hash = { 'originChamber' => 'house' }
        expect(helper.format_chamber(bill_hash)).to eq('House')
      end

      it 'falls back to chamber if originChamber missing' do
        bill_hash = { 'chamber' => 'senate' }
        expect(helper.format_chamber(bill_hash)).to eq('Senate')
      end
    end
  end

  describe '#format_last_action' do
    context 'with a hash containing latestAction' do
      it 'formats action with date' do
        bill_hash = {
          'latestAction' => {
            'text' => 'Became Public Law No: 117-108',
            'actionDate' => '2024-04-06'
          }
        }
        result = helper.format_last_action(bill_hash)
        expect(result).to include('Became Public Law No: 117-108')
        expect(result).to include('Apr 6, 2024')
      end

      it 'handles missing date' do
        bill_hash = {
          'latestAction' => {
            'text' => 'Some action'
          }
        }
        expect(helper.format_last_action(bill_hash)).to eq('Some action')
      end
    end

    context 'with a Bill model' do
      let(:bill) { create(:bill) }

      it 'returns no action message' do
        expect(helper.format_last_action(bill)).to eq('No action available')
      end
    end
  end

  describe '#format_action_date' do
    it 'formats date correctly' do
      expect(helper.format_action_date('2024-04-06')).to eq('Apr 6, 2024')
    end

    it 'handles invalid date' do
      expect(helper.format_action_date('invalid')).to eq('')
    end

    it 'handles empty string' do
      expect(helper.format_action_date('')).to eq('')
    end

    it 'handles nil' do
      expect(helper.format_action_date(nil)).to eq('')
    end
  end
end
