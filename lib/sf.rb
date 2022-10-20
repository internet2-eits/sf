# frozen_string_literal: true

require 'restforce'
require 'sf/version'
require 'sf/base'
require 'sf/account'
require 'sf/contact'
require 'sf/contact_affiliation'
require 'sf/reg_event'
require 'sf/reg_meeting'
require 'sf/reg_option'
require 'sf/reg_rate'
require 'sf/reg_registration'
require 'sf/reg_item'
require 'sf/reg_meeting_option_association'
require 'sf/session'
require 'sf/session_type'
require 'sf/track'
require 'sf/presenter'
require 'sf/sponsorship'
require 'sf/room'
require 'sf/venue'
require 'sf/opportunity'
require 'sf/service_institution'
require 'sf/report'
module Sf
  class << self
    def client
      if @client.nil?
        if File.exist?("#{::Rails.root}/config/restforce.yml")
          sfdc_auth_config = YAML.safe_load(ERB.new(File.read("#{::Rails.root}/config/restforce.yml")).result)
          @client = Restforce.new host: sfdc_auth_config['host'],
                                  username: sfdc_auth_config['username'],
                                  password: sfdc_auth_config['password'],
                                  security_token: sfdc_auth_config['security_token'],
                                  client_id: sfdc_auth_config['client_id'],
                                  client_secret: sfdc_auth_config['client_secret'],
                                  api_version: sfdc_auth_config['api_version'] || '41.0'
        end
      else
        @client
      end
    end
  end
end
