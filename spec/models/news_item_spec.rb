# frozen_string_literal: true

require 'rails_helper'

RSpec.describe NewsItem, type: :model do
  describe 'associations' do
    it 'belongs to a representative' do
      news_item = create(:news_item)
      expect(news_item.representative).to be_a(Representative)
    end
  end

  describe 'database constraints' do
    it 'requires a title at the database level' do
      news_item = NewsItem.new(link: 'http://example.com', representative: create(:representative))
      expect { news_item.save(validate: false) }.to raise_error(ActiveRecord::NotNullViolation)
    end

    it 'requires a link at the database level' do
      news_item = NewsItem.new(title: 'Test', representative: create(:representative))
      expect { news_item.save(validate: false) }.to raise_error(ActiveRecord::NotNullViolation)
    end

    it 'requires a representative at the database level' do
      news_item = NewsItem.new(title: 'Test', link: 'http://example.com')
      expect { news_item.save(validate: false) }.to raise_error(ActiveRecord::NotNullViolation)
    end
  end

  describe '.issues' do
    it 'returns the list of valid issues' do
      expect(NewsItem.issues).to be_an(Array)
      expect(NewsItem.issues).to include('Immigration', 'Climate Change', 'Free Speech')
      expect(NewsItem.issues.length).to eq(17)
    end
  end

  describe '.find_for' do
    let(:representative) { create(:representative) }
    let!(:news_item) { create(:news_item, representative: representative) }

    it 'finds news items for a representative' do
      result = NewsItem.find_for(representative.id)
      expect(result).to eq(news_item)
    end

    it 'returns nil if no news items found' do
      other_rep = create(:representative)
      result = NewsItem.find_for(other_rep.id)
      expect(result).to be_nil
    end
  end
end

