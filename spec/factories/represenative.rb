# frozen_string_literal: true

FactoryBot.define do
  factory :representative do
    name { "John Doe" }
    ocdid { '987654' }
    title { 'Senator' }
    party { 'Democrat' }
    address { "123 Main St, Washington, DC 20001" }
    phone_number { "202-555-1234" }
    website_url { "https://example.com" }
    photo_url { "https://example.com/photo.jpg" }
  end
end
