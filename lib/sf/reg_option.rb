# frozen_string_literal: true

module Sf
  class RegOption
    include Sf::Base

    def initialize(reg_option = nil)
      @reg_option = reg_option.nil? ? Restforce::SObject.new(sobject_type: 'RegOption__c') : reg_option
    end

    def method_missing(method_name, *args, &block)
      @reg_option.send(method_name, *args, &block)
    end

    def respond_to_missing?(method_name, include_private = false)
      @reg_option.respond_to?(method_name, include_private) || super
    end

    def update(attrs = {})
      attrs['Id'] = self.Id
      Sf.client.update('RegOption__c', attrs)
    end

    def self.find(id)
      new Sf.client.find('RegOption__c', id)
    end

    def self.find_by_code(code)
      found_option = where({ code__c: code }).first
      new Sf.client.find('RegOption__c', found_option.Id) unless found_option.nil?
    end

    def self.find_all_by_meeting_id(meeting_id)
      found_meeting_options = Sf::RegMeetingOptionAssociation.find_all_by_meeting_id(meeting_id)
      found_option_ids = found_meeting_options.map(&:reg_option_id__c)
      options = found_option_ids.compact.map do |option_id|
        Sf.client.find('RegOption__c', option_id)
      end
      build_collection options
    end

    def self.find_all_by_event_id(event_id)
      found_option = where({ reg_event_id__c: event_id })
      option = found_option.map do |option|
        Sf.client.find('RegOption__c', option.Id) unless option.nil?
      end
      build_collection option
    end

    def self.where(args = {})
      where = args.map { |k, v| "#{k} = \'#{v}\'" }.join(' and ')
      sobjects = Sf.client.query("select Id, Name from RegOption__c where #{where}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end
  end
end
