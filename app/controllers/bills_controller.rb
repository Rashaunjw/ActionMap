# frozen_string_literal: true

require_relative '../lib/congress'

class BillsController < ApplicationController
  BILL_TYPES = [
    ['All Types', 'all'],
    ['House Resolution', 'hr'],
    ['Senate Bill', 's'],
    ['House Resolution', 'hres'],
    ['Senate Resolution', 'sres'],
    ['House Joint Resolution', 'hjres'],
    ['Senate Joint Resolution', 'sjres'],
    ['House Concurrent Resolution', 'hconres'],
    ['Senate Concurrent Resolution', 'sconres']
  ].freeze

  def index
    @bill_types = BILL_TYPES
    @congress = params[:congress]&.to_i || 118
    @selected_type = params[:bill_type] || 'all'
    
    @bills = []
    @total_results = 0
    @results_shown = 0

    # Only search if we have valid parameters or no parameters (default to 50 most recent)
    if params[:search].present? || params[:congress].present? || params[:bill_type].present? || params.empty?
      begin
        api_key = get_api_key
        client = Congress::Client.new(api_key)
        
        if params[:bill_type].present? && params[:bill_type] != 'all' && params[:congress].present?
          # Search by congress and bill type
          response = client.bills(congress: @congress, type: @selected_type, limit: 50)
          bills_data = response.get
        elsif params.empty? || params[:search] == 'Search'
          # Get 50 most recent bills (no parameters or search button clicked)
          bills_data = client.get('/bill', { limit: 50 })
        else
          # Default: get 50 most recent bills
          bills_data = client.get('/bill', { limit: 50 })
        end

        if bills_data.is_a?(Hash) && bills_data['bills']
          @bills = bills_data['bills']
          @total_results = bills_data.dig('pagination', 'count') || @bills.length
          @results_shown = @bills.length
        elsif bills_data.is_a?(Array)
          @bills = bills_data
          @total_results = @bills.length
          @results_shown = @bills.length
        end
      rescue Congress::Error => e
        flash[:alert] = "Error fetching bills: #{e.message}"
        Rails.logger.error "Congress API error: #{e.message}"
      rescue ArgumentError => e
        flash[:alert] = "API configuration error: #{e.message}"
        Rails.logger.error "API configuration error: #{e.message}"
      end
    end
  end

  def show
    @bill = Bill.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to bills_path, alert: 'Bill not found.'
  end

  def create
    begin
      api_key = get_api_key
      client = Congress::Client.new(api_key)
      
      # Fetch full bill details including summary
      bill_detail = client.bill_detail(
        congress: params[:congress].to_i,
        bill_type: params[:bill_type],
        bill_number: params[:number].to_i
      )

      # Extract summary from bill detail
      summary = extract_summary(bill_detail)
      
      # Extract last action
      last_action = extract_last_action(bill_detail)

      # Create or find existing bill
      @bill = Bill.find_or_initialize_by(
        congress: params[:congress].to_i,
        number: params[:number].to_i,
        type: params[:bill_type]
      )

      @bill.title = params[:title] || bill_detail.dig('title') || 'No title available'
      @bill.original_chamber = params[:original_chamber] || bill_detail.dig('originChamber') || ''
      @bill.summary = summary

      if @bill.save
        redirect_to bill_path(@bill), notice: 'Bill was successfully saved.'
      else
        redirect_to bills_path, alert: "Error saving bill: #{@bill.errors.full_messages.join(', ')}"
      end
    rescue Congress::Error => e
      redirect_to bills_path, alert: "Error fetching bill details: #{e.message}"
    rescue ArgumentError => e
      redirect_to bills_path, alert: "API configuration error: #{e.message}"
    end
  end

  private

  def get_api_key
    ENV.fetch('CONGRESS_GOV_API_KEY', Rails.application.credentials.congress_gov_api_key)
  end

  def extract_summary(bill_detail)
    # Try multiple possible locations for summary
    summary = bill_detail.dig('summary', 'text') ||
              bill_detail.dig('summary') ||
              bill_detail.dig('latestAction', 'text') ||
              'No summary available'
    
    # If summary is a hash, try to get text from it
    summary = summary['text'] if summary.is_a?(Hash) && summary['text']
    
    summary.to_s
  end

  def extract_last_action(bill_detail)
    bill_detail.dig('latestAction', 'text') || bill_detail.dig('latestAction') || 'No action available'
  end
end
