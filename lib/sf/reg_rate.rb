# frozen_string_literal: true

module Sf
  class RegRate
    include Sf::Base

    def initialize(reg_rate = nil)
      @reg_rate = reg_rate.nil? ? Restforce::SObject.new(sobject_type: 'RegRate__c') : reg_rate
    end

    def method_missing(method_name, *args, &block)
      @reg_rate.send(method_name, *args, &block)
    end

    def respond_to_missing?(method_name, include_private = false)
      @reg_rate.respond_to?(method_name, include_private) || super
    end

    def update(attrs = {})
      attrs['Id'] = self.Id
      Sf.client.update!('RegRate__c', attrs)
    end

    def self.find(id)
      new Sf.client.find('RegRate__c', id)
    end

    def self.find_by_code(code)
      found_rate = where({ code__c: code }).first
      new Sf.client.find('RegRate__c', found_rate.Id) unless found_rate.nil?
    end

    def self.find_all_by_meeting_id(meeting_id)
      found_rates = where({ reg_meeting_id__c: meeting_id })
      rates = found_rates.map do |rate|
        Sf.client.find('RegRate__c', rate.Id) unless rate.nil?
      end
      build_collection rates
    end

    def self.where(args = {})
      where = args.map { |k, v| "#{k} = \'#{v}\'" }.join(' and ')
      sobjects = Sf.client.query("select Id, Name from RegRate__c where #{where}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end
  end
end
