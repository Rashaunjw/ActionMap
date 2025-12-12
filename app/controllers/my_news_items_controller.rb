# frozen_string_literal: true

require_relative '../../app/lib/news_api'

class MyNewsItemsController < ApplicationController
  before_action :require_login!

  before_action :set_representative
  before_action :set_representatives_list
  before_action :set_news_item, only: %i[edit update destroy]

  # Page 1: Search form (select Representative and Issue)
  def new
    @news_item = NewsItem.new
  end

  # Page 2: Search News API and display results
  def search
    if request.post?
      representative_id = params[:news_item][:representative_id]
      issue = params[:news_item][:issue]

      if representative_id.blank? || issue.blank?
        flash[:error] = 'Please select both a Representative and an Issue.'
        @representative = Representative.find(params[:representative_id] || @representative.id)
        redirect_to representative_new_my_news_item_path(@representative)
        return
      end

      @representative = Representative.find(representative_id)
      @issue = issue
      @articles = fetch_articles_from_api(issue)
      @news_item = NewsItem.new(representative_id: representative_id, issue: issue)
    else
      # GET request - show search form (redirect to new)
      redirect_to representative_new_my_news_item_path(@representative)
    end
  rescue NewsApi::Error => e
    flash[:error] = "Error fetching articles: #{e.message}"
    @articles = []
    @representative = Representative.find(params[:representative_id] || @representative.id)
    @news_item = NewsItem.new(representative_id: @representative.id)
  end

  def edit
    # Make sure to save the news item creator
  end

  def create
    # Handle article selection from News API results
    if params[:selected_article_index].present?
      article_index = params[:selected_article_index].to_i
      articles = JSON.parse(params[:articles_json]) if params[:articles_json].present?
      
      if articles && articles[article_index]
        selected_article = articles[article_index]
        @news_item = NewsItem.new(
          title: selected_article['title'],
          link: selected_article['url'],
          description: selected_article['description'],
          representative_id: params[:news_item][:representative_id],
          issue: params[:news_item][:issue],
          rating: params[:news_item][:rating]
        )
      else
        flash[:error] = 'Please select an article.'
        @representative = Representative.find(params[:news_item][:representative_id])
        redirect_to representative_search_my_news_item_path(@representative)
        return
      end
    else
      # If no article selected and no articles_json, redirect with error
      unless params[:articles_json].present?
        flash[:error] = 'Please select an article.'
        @representative = Representative.find(params[:news_item][:representative_id])
        redirect_to representative_search_my_news_item_path(@representative)
        return
      end
      # Fallback to original form behavior (for non-API flow)
      @news_item = NewsItem.new(news_item_params)
    end

    if @news_item&.valid? && @news_item.save
      redirect_to representative_news_item_path(@news_item.representative, @news_item),
                  notice: 'News item was successfully created.'
    else
      # If save fails, re-render the search results page
      @representative = @news_item.representative || Representative.find(params[:news_item][:representative_id])
      @issue = @news_item.issue || params[:news_item][:issue]
      @articles = JSON.parse(params[:articles_json]) if params[:articles_json].present?
      @articles ||= []
      render :search, status: :unprocessable_entity
    end
  end

  def update
    update_values = news_item_params
    # BEIGN SOLUTION CS169
    args = news_item_update_params
    rating = Rating.find_or_create_by(user: current_user, news_item: @news_item)
    rating.update(value: args['rating'])
    rating.save

    total_ratings = @news_item.ratings.pluck(:value).inject(:+)
    update_values[:rating] = total_ratings / @news_item.ratings.size

    if @news_item.update(update_values)
      redirect_to representative_news_item_path(@representative, @news_item),
                  notice: 'News item was successfully updated.'
    else
      render :edit, error: 'An error occurred when updating the news item.'
    end
  end

  def destroy
    @news_item.destroy
    redirect_to representative_news_items_path(@representative),
                notice: 'News was successfully destroyed.'
  end

  private

  def set_representative
    @representative = Representative.find(
      params[:representative_id]
    )
  end

  def set_representatives_list
    @representatives_list = Representative.all.map { |r| [r.name, r.id] }
  end

  def set_news_item
    @news_item = NewsItem.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def news_item_params
    params.require(:news_item).permit(:news, :title, :issue, :description, :link, :representative_id, :rating)
  end

  def news_item_update_params
    params.require(:news_item).permit(:rating)
  end

  def get_api_key
    ENV.fetch('NEWS_API_KEY', Rails.application.credentials.news_api_key)
  end

  def fetch_articles_from_api(issue)
    api_key = get_api_key
    raise NewsApi::Error, 'News API key is not configured' if api_key.blank?

    client = NewsApi::Client.new(api_key)
    client.search_articles(issue, limit: 5)
  end
end
