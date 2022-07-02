# frozen_string_literal: true

module Sf
  class ContactAffiliation
    include Sf::Base
    API_NAME = 'Contact_Affiliation__c'
    # FIELDS = [
    #  'Account__c', 'Contact__c', 'Contact_Email__c', 'Contact_Name__c',
    #  'End_Date__c', 'Primary__c', 'Program__c', 'Role__c', 'Service__c',
    #  'Status__c', 'Title__c'
    # ]
    FIELDS = %w[
      Account__c Contact__c Contact_Email__c Contact_Name__c
      Program__c Role__c Service__c
      Status__c Title__c
    ].freeze
    FIELDS_SELECT_STR = FIELDS.join(', ')

    def initialize(contact_affiliation = nil)
      @contact_affiliation = contact_affiliation
    end

    def account
      new Sf::Account.find('Account', Account__c)
    end

    def method_missing(method_name, *args, &block)
      @contact_affiliation.send(method_name, *args, &block)
    end

    def respond_to_missing?(method_name, include_private = false)
      @contact_affiliation.respond_to?(method_name, include_private) || super
    end

    def self.where(args = {})
      where = args.map { |k, v| "#{k} = \'#{v}\'" }.join(' and ')
      sobjects = Sf.client.query("select #{FIELDS_SELECT_STR} from #{API_NAME} where #{where}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end
  end
end
