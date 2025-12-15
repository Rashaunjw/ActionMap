# frozen_string_literal: true

FactoryBot.define do
  factory :county do
    name { "Test County" }
    fips_code { 1 }
    fips_class { "H1" }
    association :state
  end
end

