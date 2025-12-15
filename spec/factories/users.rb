# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    uid { "12345" }
    provider { :google_oauth2 }
    email { "test@example.com" }
    first_name { "Test" }
    last_name { "User" }
  end

  factory :github_user, class: 'User' do
    uid { "67890" }
    provider { :github }
    email { "github@example.com" }
    first_name { "GitHub" }
    last_name { "User" }
  end
end

