# frozen_string_literal: true

module Sf
  class Sponsorship
    include Sf::Base
    attr_reader :sobject
    attr_accessor :sponsor

    def initialize(sobject = nil)
      @sobject = sobject.nil? ? Restforce::SObject.new(sobject_type: 'EventSponsorship__c') : sobject
    end

    def method_missing(method_name, *args, &block)
      @sobject.send(method_name, *args, &block)
    end

    def respond_to_missing?(method_name, include_private = false)
      @sobject.respond_to?(method_name, include_private) || super
    end

    def attrs_from_sponsor
      attrs = {}
      attrs['cms_sponsor_id__c'] = sponsor.id
      attrs['cms_sponsor_name__c'] = sponsor.sponsor_name
      attrs['event__c'] = sponsor.sf_event_id
      attrs['logo_url__c'] = sponsor.image
      attrs['sponsor__c'] = sponsor.sf_id unless sponsor.sf_id.blank?
      attrs['sponsorship_type__c'] = sponsor.sponsorship_type.try(:humanize)
      attrs
    end

    def create_from_sponsor
      Sf.client.create!('EventSponsorship__c', attrs_from_sponsor) if sponsor.present?
    end

    def update_from_sponsor
      attrs = attrs_from_sponsor
      attrs['Id'] = self.Id
      Sf.client.update!('EventSponsorship__c', attrs) if sponsor.present?
    end

    def self.by_event_code(code)
      event = Sf::RegEvent.find_by(code__c: code)
      where(event__c: event.Id) unless event.blank?
    end

    def self.where(args = {})
      where = args.map { |k, v| "#{k} = \'#{v}\'" }.join(' and ')
      sobjects = Sf.client.query("select Id, event__c, contact__c, sponsor__c, logo_url__c,
                               cms_sponsor_id__c, cms_sponsor_name__c, sponsorship_type__c
                               from EventSponsorship__c where #{where}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end
  end
end
