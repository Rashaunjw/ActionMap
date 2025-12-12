# frozen_string_literal: true

require 'rails_helper'

describe MyNewsItemsController do
  let(:representative) { create(:representative) }
  let(:api_key) { 'test_news_api_key' }
  let(:mock_client) { instance_double(NewsApi::Client) }
  let(:mock_user) { double('User', id: 1) }

  before do
    allow(controller).to receive(:current_user).and_return(mock_user)
    allow(controller).to receive(:require_login!).and_return(true)
    allow(ENV).to receive(:fetch).with('NEWS_API_KEY', anything).and_return(api_key)
    allow(Rails.application.credentials).to receive(:news_api_key).and_return(nil)
    allow(NewsApi::Client).to receive(:new).with(api_key).and_return(mock_client)
  end

  describe 'GET #new' do
    it 'returns http success' do
      get :new, params: { representative_id: representative.id }
      expect(response).to have_http_status(:success)
    end

    it 'assigns @news_item' do
      get :new, params: { representative_id: representative.id }
      expect(assigns(:news_item)).to be_a_new(NewsItem)
    end
  end

  describe 'POST #search' do
    let(:issue) { 'Immigration' }
    let(:mock_articles) do
      [
        { title: 'Article 1', url: 'https://example.com/1', description: 'Description 1' },
        { title: 'Article 2', url: 'https://example.com/2', description: 'Description 2' },
        { title: 'Article 3', url: 'https://example.com/3', description: 'Description 3' },
        { title: 'Article 4', url: 'https://example.com/4', description: 'Description 4' },
        { title: 'Article 5', url: 'https://example.com/5', description: 'Description 5' }
      ]
    end

    context 'with valid parameters' do
      it 'returns http success' do
        allow(mock_client).to receive(:search_articles).with(issue, limit: 5).and_return(mock_articles)
        
        post :search, params: {
          representative_id: representative.id,
          news_item: { representative_id: representative.id, issue: issue }
        }
        expect(response).to have_http_status(:success)
      end

      it 'assigns @articles' do
        allow(mock_client).to receive(:search_articles).with(issue, limit: 5).and_return(mock_articles)
        
        post :search, params: {
          representative_id: representative.id,
          news_item: { representative_id: representative.id, issue: issue }
        }
        expect(assigns(:articles)).to eq(mock_articles)
      end

      it 'assigns @issue' do
        allow(mock_client).to receive(:search_articles).with(issue, limit: 5).and_return(mock_articles)
        
        post :search, params: {
          representative_id: representative.id,
          news_item: { representative_id: representative.id, issue: issue }
        }
        expect(assigns(:issue)).to eq(issue)
      end
    end

    context 'with missing parameters' do
      it 'redirects with error when representative_id is missing' do
        post :search, params: {
          representative_id: representative.id,
          news_item: { issue: issue }
        }
        expect(response).to redirect_to(representative_new_my_news_item_path(representative))
        expect(flash[:error]).to be_present
      end

      it 'redirects with error when issue is missing' do
        post :search, params: {
          representative_id: representative.id,
          news_item: { representative_id: representative.id }
        }
        expect(response).to redirect_to(representative_new_my_news_item_path(representative))
        expect(flash[:error]).to be_present
      end
    end

    context 'when API returns error' do
      it 'handles API errors gracefully' do
        allow(mock_client).to receive(:search_articles).and_raise(NewsApi::Error, 'API error')
        
        post :search, params: {
          representative_id: representative.id,
          news_item: { representative_id: representative.id, issue: issue }
        }
        expect(flash[:error]).to be_present
        expect(assigns(:articles)).to eq([])
      end
    end
  end

  describe 'POST #create' do
    let(:issue) { 'Immigration' }
    let(:selected_article) do
      { 'title' => 'Test Article', 'url' => 'https://example.com/test', 'description' => 'Test description' }
    end
    let(:articles_json) { [selected_article].to_json }

    context 'with selected article from API' do
      it 'creates a new news item' do
        expect do
          post :create, params: {
            representative_id: representative.id,
            news_item: {
              representative_id: representative.id,
              issue: issue,
              rating: '5'
            },
            selected_article_index: '0',
            articles_json: articles_json
          }
        end.to change(NewsItem, :count).by(1)
      end

      it 'redirects to the news item show page' do
        post :create, params: {
          representative_id: representative.id,
          news_item: {
            representative_id: representative.id,
            issue: issue,
            rating: '5'
          },
          selected_article_index: '0',
          articles_json: articles_json
        }
        news_item = NewsItem.last
        expect(response).to redirect_to(representative_news_item_path(representative, news_item))
      end

      it 'saves the article data from API' do
        post :create, params: {
          representative_id: representative.id,
          news_item: {
            representative_id: representative.id,
            issue: issue,
            rating: '5'
          },
          selected_article_index: '0',
          articles_json: articles_json
        }
        news_item = NewsItem.last
        expect(news_item.title).to eq(selected_article['title'])
        expect(news_item.link).to eq(selected_article['url'])
        expect(news_item.description).to eq(selected_article['description'])
        expect(news_item.issue).to eq(issue)
        expect(news_item.rating).to eq(5.0)
      end
    end

    context 'without selected article' do
      it 'redirects with error' do
        post :create, params: {
          representative_id: representative.id,
          news_item: {
            representative_id: representative.id,
            issue: issue,
            rating: '5'
          }
        }
        expect(response).to redirect_to(representative_search_my_news_item_path(representative))
        expect(flash[:error]).to be_present
      end
    end
  end
end

