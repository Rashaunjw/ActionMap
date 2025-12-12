# frozen_string_literal: true

namespace :db do
  desc 'Seed news items for all representatives (works in any environment)'
  task seed_news_items: :environment do
    require_relative '../../db/seed_data'
    
    puts 'Seeding news items...'
    count_before = NewsItem.count
    
    SeedData.representatives.each do |rep|
      rep_model = Representative.find_or_create_by(name: rep[:name])
      rep[:news_items].each do |news_item|
        NewsItem.find_or_create_by(
          representative: rep_model,
          title: news_item[:title],
          description: news_item[:description],
          link: news_item[:link]
        )
      end
    end
    
    count_after = NewsItem.count
    puts "Seeded #{count_after - count_before} new news items"
    puts "Total news items: #{count_after}"
  end
end

