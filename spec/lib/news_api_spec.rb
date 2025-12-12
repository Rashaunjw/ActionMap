# frozen_string_literal: true

require 'rails_helper'
require_relative '../../app/lib/news_api'

describe NewsApi::Client do
  let(:api_key) { 'test_api_key' }
  let(:client) { NewsApi::Client.new(api_key) }

  describe '#initialize' do
    it 'raises error when API key is missing' do
      expect { NewsApi::Client.new(nil) }.to raise_error(ArgumentError, 'API key is missing')
      expect { NewsApi::Client.new('') }.to raise_error(ArgumentError, 'API key is missing')
      expect { NewsApi::Client.new('   ') }.to raise_error(ArgumentError, 'API key is missing')
    end

    it 'initializes with valid API key' do
      expect { NewsApi::Client.new(api_key) }.not_to raise_error
    end
  end

  describe '#search_articles' do
    let(:query) { 'Immigration' }
    let(:mock_response) { instance_double(Faraday::Response) }
    let(:mock_conn) { instance_double(Faraday::Connection) }

    before do
      allow(Faraday).to receive(:new).and_return(mock_conn)
      allow(mock_conn).to receive(:get).and_return(mock_response)
    end

    context 'with successful response' do
      let(:articles_data) do
        {
          'articles' => [
            { 'title' => 'Article 1', 'url' => 'https://example.com/1', 'description' => 'Desc 1' },
            { 'title' => 'Article 2', 'url' => 'https://example.com/2', 'description' => 'Desc 2' },
            { 'title' => 'Article 3', 'url' => 'https://example.com/3', 'description' => 'Desc 3' },
            { 'title' => 'Article 4', 'url' => 'https://example.com/4', 'description' => 'Desc 4' },
            { 'title' => 'Article 5', 'url' => 'https://example.com/5', 'description' => 'Desc 5' }
          ]
        }
      end

      it 'returns formatted articles' do
        allow(mock_response).to receive(:status).and_return(200)
        allow(mock_response).to receive(:body).and_return(articles_data)

        result = client.search_articles(query)
        expect(result.length).to eq(5)
        expect(result.first[:title]).to eq('Article 1')
        expect(result.first[:url]).to eq('https://example.com/1')
        expect(result.first[:description]).to eq('Desc 1')
      end

      it 'limits results to 5 articles' do
        large_articles_data = {
          'articles' => (1..10).map do |i|
            { 'title' => "Article #{i}", 'url' => "https://example.com/#{i}", 'description' => "Desc #{i}" }
          end
        }
        allow(mock_response).to receive(:status).and_return(200)
        allow(mock_response).to receive(:body).and_return(large_articles_data)

        result = client.search_articles(query, limit: 5)
        expect(result.length).to eq(5)
      end
    end

    context 'with error responses' do
      it 'raises error for 401 Unauthorized' do
        allow(mock_response).to receive(:status).and_return(401)
        allow(mock_response).to receive(:body).and_return({})

        expect { client.search_articles(query) }.to raise_error(NewsApi::Error, /Unauthorized/)
      end

      it 'raises error for 429 Rate Limit' do
        allow(mock_response).to receive(:status).and_return(429)
        allow(mock_response).to receive(:body).and_return({})

        expect { client.search_articles(query) }.to raise_error(NewsApi::Error, /Rate limit/)
      end

      it 'raises error for 400 Bad Request' do
        allow(mock_response).to receive(:status).and_return(400)
        allow(mock_response).to receive(:body).and_return({ 'message' => 'Invalid query' })

        expect { client.search_articles(query) }.to raise_error(NewsApi::Error, /Bad request/)
      end
    end
  end
end

