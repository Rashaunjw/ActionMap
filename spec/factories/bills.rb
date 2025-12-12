# == Schema Information
#
# Table name: bills
#
#  id               :integer          not null, primary key
#  congress         :integer
#  number           :integer
#  original_chamber :string
#  summary          :text
#  title            :string
#  type             :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
FactoryBot.define do
  factory :bill do
    title { "Test Bill Title" }
    congress { 118 }
    number { 1 }
    original_chamber { "house" }
    type { "hr" }
    summary { "This is a test bill summary for testing purposes." }
  end
end
