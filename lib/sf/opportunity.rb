# frozen_string_literal: true

module Sf
  class Opportunity
    include Sf::Base
    attr_reader :sobject

    FIELDS = %w[
      Id Name AccountId CloseDate IsClosed IsWon StageName
      Amount Type Bill_to_Contact__c Priority__c Private__c
      Program__c Division__c Sold_to_Contact__c Term__c
    ].freeze
    FIELDS_SELECT_STR = FIELDS.join(', ')

    def initialize(sobject = nil)
      if sobject.nil?
        mash_obj = Restforce::Mash.build({ type: 'Opportunity' }, Sf.client)
        @sobject = Restforce::SObject.new({ attributes: mash_obj }, Sf.client)
      else
        @sobject = sobject
      end
    end

    def method_missing(method_name, *args, &block)
      @sobject.send(method_name, *args, &block)
    end

    def respond_to_missing?(method_name, include_private = false)
      @sobject.respond_to?(method_name, include_private) || super
    end

    def self.inc_participations(since_date = nil)
      since_date ||= Date.today
      since = since_date.to_date.to_s
      sobjects = Sf.client.query("select #{FIELDS_SELECT_STR} from Opportunity where Name like '%InCommon Participation%' and IsWon = true and CloseDate >= #{since}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end

    def self.cert_subscribers(since_date = nil)
      since_date ||= Date.today
      since = since_date.to_date.to_s
      sobjects = Sf.client.query("select #{FIELDS_SELECT_STR} from Opportunity where Name like '%Certificate Service%' and (not Type like '%Existing Business%') and IsWon = true and CloseDate >= #{since}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end

    def self.eduroam_opportunities
      stages = "('Closed Won', 'Negotiation/Review', 'Transferred Internally', 'Proposal/Price Quote', 'Prospecting')"
      sobjects = Sf.client.query("select #{FIELDS_SELECT_STR}, Account.Name from Opportunity where Name like '%Trust and Identity - eduroam%' and StageName in #{stages}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end

    # stages
    # "Prospecting", "Closed Won", "Proposal/Price Quote", "Closed Lost",
    # "Negotiation/Review", "INACTIVE", "Value Proposition",
    # "Transferred Internally", "Referred", "Id. Decision Makers",
    # "Needs Analysis", "Qualification", "Perception Analysis"
  end
end
