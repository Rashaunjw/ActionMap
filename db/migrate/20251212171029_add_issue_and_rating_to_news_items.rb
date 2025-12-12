class AddIssueAndRatingToNewsItems < ActiveRecord::Migration[7.2]
  def change
    add_column :news_items, :issue, :string
    add_column :news_items, :rating, :decimal
  end
end
