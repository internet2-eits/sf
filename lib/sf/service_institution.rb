# frozen_string_literal: true

module Sf
  class ServiceInstitution
    include Sf::Base
    API_NAME = 'Service_Institution__c'
    FIELDS = %w[
      Id Name Account_ID__c Current_Phase__c Do_Not_Publish__c
      Provider__c Service__c Service_End_Date__c Service_Provider__c
      Service_Start_Date__c Subscription__c Supporting_Institution__c
      Tier_of_Support__c
    ].freeze
    FIELDS_SELECT_STR = FIELDS.join(', ')

    def initialize(service_institution = nil)
      @service_institution = service_institution
    end

    def account
      new Sf::Account.find('Account', Supporting_Institution__c)
    end

    def method_missing(method_name, *args, &block)
      @contact_affiliation.send(method_name, *args, &block)
    end

    def respond_to_missing?(method_name, include_private = false)
      @contact_affiliation.respond_to?(method_name, include_private) || super
    end

    def self.find(id)
      new Sf.client.find('ServiceInstitution__c', id)
    end

    def self.where(args = {})
      where = args.map { |k, v| "#{k} = \'#{v}\'" }.join(' and ')
      sobjects = Sf.client.query("select #{FIELDS_SELECT_STR} from #{API_NAME} where #{where}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end
  end
end
