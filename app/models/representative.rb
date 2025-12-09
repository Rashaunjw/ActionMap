# frozen_string_literal: true

# == Schema Information
#
# Table name: representatives
#
#  id           :integer          not null, primary key
#  address      :string
#  name         :string
#  ocdid        :string
#  party        :string
#  phone_number :string
#  photo_url    :string
#  title        :string
#  website_url  :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
class Representative < ApplicationRecord
  has_many :news_items, dependent: :delete_all

  # Review the Geocodio docs
  # https://www.geocod.io/docs/#congressional-districts
  def self.geocodio_search(query)
    geocodio_api_key = ENV.fetch('GEOCODIO_API_KEY', Rails.application.credentials.geocodio_api_key)
    raise ArgumentError, 'Missing GEOCODIO_API_KEY' if geocodio_api_key.blank?

    geocodio = Geocodio::Gem.new(geocodio_api_key)
    geocodio.geocode(query, ['cd'])
  end

  # NOTE: This info only grabs data for the most likely represenative district
  # given a search. It would be good to adapt this to show all possible
  # matching representatives for a search / county.
  # See https://www.geocod.io/docs/#data-appends-fields
  def self.civic_api_to_representative_params(rep_info)
    reps = []
    response = rep_info['results'][0]['response']
    fields = response['results'][0]['fields']
    @legislators = fields['congressional_districts'][0]['current_legislators']

    @legislators.each_with_index do |official, _index|
      official['name'] = "#{official.dig('bio', 'first_name')} #{official.dig('bio', 'last_name')}"
      title = official['type']
      # Inspect all the data that's there to make part 1 easier.
      # Rails.logger.debug official
      # official.dig('bio', 'party')
      ocdid = official['govtrack_id']
      reps << Representative.find_rep(official, ocdid: ocdid, title: title)
    end
    reps
  end

  def self.find_rep(official, title: '', ocdid: '')
    # Use ocdid (govtrack_id) as unique identifier to avoid duplicates
    rep = Representative.find_or_initialize_by(ocdid: ocdid)
    rep.name = official['name']
    rep.title = title
    rep.party = official['party']
    rep.photo_url = official['photo_url']
    
    # Extract address, phone, and website from Geocodio API response
    # Address is typically in contact.office or office fields
    if official['contact']
      rep.phone_number = official.dig('contact', 'phone') || official.dig('contact', 'office_phone')
      rep.website_url = official.dig('contact', 'website') || official.dig('contact', 'url')
      
      # Build address from contact fields
      address_parts = []
      address_parts << official.dig('contact', 'office') if official.dig('contact', 'office')
      address_parts << official.dig('contact', 'street') if official.dig('contact', 'street')
      address_parts << official.dig('contact', 'city') if official.dig('contact', 'city')
      address_parts << official.dig('contact', 'state') if official.dig('contact', 'state')
      address_parts << official.dig('contact', 'zip') if official.dig('contact', 'zip')
      rep.address = address_parts.join(', ') if address_parts.any?
    end
    
    rep.save
    rep
  end

  def update_from_geocodio(official)
    self.title = official['type']
    self.ocdid = official['govtrack_id']
    self.party = official['party']
    self.photo_url = official['photo_url']
    
    # Extract address, phone, and website
    if official['contact']
      self.phone_number = official.dig('contact', 'phone') || official.dig('contact', 'office_phone')
      self.website_url = official.dig('contact', 'website') || official.dig('contact', 'url')
      
      # Build address from contact fields
      address_parts = []
      address_parts << official.dig('contact', 'office') if official.dig('contact', 'office')
      address_parts << official.dig('contact', 'street') if official.dig('contact', 'street')
      address_parts << official.dig('contact', 'city') if official.dig('contact', 'city')
      address_parts << official.dig('contact', 'state') if official.dig('contact', 'state')
      address_parts << official.dig('contact', 'zip') if official.dig('contact', 'zip')
      self.address = address_parts.join(', ') if address_parts.any?
    end
    
    save!
    self
  end
end
