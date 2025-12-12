# frozen_string_literal: true

module BillsHelper
  # Format bill number as "HR 123" or "SR 999"
  def format_bill_number(bill)
    if bill.is_a?(Hash)
      bill_type = bill['type']&.downcase || ''
      number = bill['number'] || ''
    else
      bill_type = bill.type&.downcase || ''
      number = bill.number || ''
    end

    shorthand = bill_type_to_shorthand(bill_type)
    "#{shorthand} #{number}"
  end

  # Convert bill type to shorthand format
  def bill_type_to_shorthand(bill_type)
    case bill_type.to_s.downcase
    when 'hr'
      'HR'
    when 's'
      'SR'
    when 'hres'
      'HRes'
    when 'sres'
      'SRes'
    when 'hjres'
      'HJRes'
    when 'sjres'
      'SJRes'
    when 'hconres'
      'HConRes'
    when 'sconres'
      'SConRes'
    else
      bill_type.to_s.upcase
    end
  end

  # Format chamber name
  def format_chamber(bill)
    if bill.is_a?(Hash)
      chamber = bill['originChamber'] || bill['chamber'] || ''
    else
      chamber = bill.original_chamber || ''
    end

    chamber.to_s.capitalize
  end

  # Format last action with date
  def format_last_action(bill)
    if bill.is_a?(Hash)
      last_action = bill['latestAction'] || {}
      action_text = last_action['text'] || last_action.to_s
      action_date = last_action['actionDate'] || bill['updateDate']
    else
      # For saved bills, we might not have this info
      return 'No action available'
    end

    return 'No action available' if action_text.blank?

    formatted_date = format_action_date(action_date)
    
    if formatted_date.present?
      "#{action_text} on #{formatted_date}"
    else
      action_text
    end
  end

  # Format action date as "Mon, dd, YYYY" (e.g., "Apr 6, 2024")
  def format_action_date(date_string)
    return '' if date_string.blank?

    begin
      date = Date.parse(date_string.to_s)
      date.strftime('%b %d, %Y')
    rescue ArgumentError
      ''
    end
  end
end
