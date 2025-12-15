# frozen_string_literal: true

FactoryBot.define do
  factory :news_item do
    title { "Test News Article" }
    link { "http://example.com/article" }
    description { "Test description" }
    issue { "Immigration" }
    association :representative
  end
end

