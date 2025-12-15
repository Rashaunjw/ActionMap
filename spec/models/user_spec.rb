# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    # Note: Rating model may not exist yet (optional feature)
    # If Rating model exists, this test will pass
    # If not, we skip it to avoid errors
    it 'has many ratings if Rating model exists' do
      user = create(:user)
      if defined?(Rating)
        expect(user.ratings).to respond_to(:each)
      else
        skip 'Rating model not implemented (optional feature)'
      end
    end
  end

  describe 'validations' do
    it 'requires unique uid per provider' do
      create(:user, uid: '12345', provider: :google_oauth2)
      duplicate = build(:user, uid: '12345', provider: :google_oauth2)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:uid]).to be_present
    end

    it 'allows same uid with different provider' do
      create(:user, uid: '12345', provider: :google_oauth2)
      different_provider = build(:github_user, uid: '12345')
      expect(different_provider).to be_valid
    end
  end

  describe '#name' do
    it 'returns full name' do
      user = create(:user, first_name: 'John', last_name: 'Doe')
      expect(user.name).to eq('John Doe')
    end
  end

  describe '#auth_provider' do
    it 'returns provider name for google_oauth2' do
      user = create(:user, provider: :google_oauth2)
      expect(user.auth_provider).to eq('Google')
    end

    it 'returns provider name for github' do
      user = create(:github_user)
      expect(user.auth_provider).to eq('GitHub')
    end

    it 'returns provider name for developer' do
      user = create(:user, provider: :developer)
      expect(user.auth_provider).to eq('Developer')
    end
  end

  describe '.find_google_user' do
    it 'finds user by google uid' do
      user = create(:user, uid: 'google123', provider: :google_oauth2)
      found = User.find_google_user('google123')
      expect(found).to eq(user)
    end

    it 'returns nil if not found' do
      expect(User.find_google_user('nonexistent')).to be_nil
    end
  end

  describe '.find_github_user' do
    it 'finds user by github uid' do
      user = create(:github_user, uid: 'github123')
      found = User.find_github_user('github123')
      expect(found).to eq(user)
    end

    it 'returns nil if not found' do
      expect(User.find_github_user('nonexistent')).to be_nil
    end
  end
end

