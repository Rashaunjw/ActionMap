# frozen_string_literal: true

require 'faraday'
require 'json'

module NewsApi
  class Client
    BASE_URL = 'https://newsapi.org/v2'

    def initialize(api_key)
      raise ArgumentError, 'API key is missing' if api_key.nil? || api_key.strip.empty?

      @api_key = api_key
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request :url_encoded
        f.response :json
        f.adapter Faraday.default_adapter
      end
    end

    # Search for articles by query (issue)
    # Returns top 5 articles with title, url, and description
    def search_articles(query, limit: 5)
      response = @conn.get('/everything') do |req|
        req.params = {
          q: query,
          apiKey: @api_key,
          pageSize: limit,
          sortBy: 'relevancy',
          language: 'en'
        }
        req.headers['Accept'] = 'application/json'
      end

      handle_response(response)
    end

    private

    def handle_response(response)
      case response.status
      when 200
        articles = response.body['articles'] || []
        # Extract only the fields we need: title, url, description
        articles.first(5).map do |article|
          {
            title: article['title'] || 'No title',
            url: article['url'] || '',
            description: article['description'] || article['content'] || 'No description available'
          }
        end
      when 401
        raise Error, 'Unauthorized: Invalid API key'
      when 429
        raise Error, 'Rate limit exceeded. Please try again later.'
      when 400
        raise Error, "Bad request: #{response.body['message'] || 'Invalid parameters'}"
      else
        raise Error, "API error: #{response.status} - #{response.body}"
      end
    end
  end

  class Error < StandardError; end
end

