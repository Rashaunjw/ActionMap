# frozen_string_literal: true

FactoryBot.define do
  factory :state do
    name { "Tennessee" }
    symbol { "TN" }
    fips_code { 47 }
    is_territory { 0 }
    lat_min { 34.9829 }
    lat_max { 36.6781 }
    long_min { -90.3103 }
    long_max { -81.6469 }
  end
end

