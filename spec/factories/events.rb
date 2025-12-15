# frozen_string_literal: true

FactoryBot.define do
  factory :event do
    name { "Test Event" }
    description { "Test event description" }
    start_time { 1.day.from_now }
    end_time { 2.days.from_now }
    association :county
  end
end

