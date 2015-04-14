class Sf::Opportunity
  include Sf::Base
  attr_reader :sobject

  FIELDS = [
    'Id', 'Name', 'AccountId', 'CloseDate', 'IsClosed', 'IsWon', 'StageName', 
    'Amount', 'Type', 'Bill_to_Contact__c', 'Priority__c', 'Private__c',
    'Program__c', 'Division__c', 'Sold_to_Contact__c', 'Term__c' 
  ]
  FIELDS_SELECT_STR = FIELDS.join(', ')

  def initialize(sobject=nil)
    if sobject.nil?
      mash_obj = Restforce::Mash.build({type: 'Opportunity'}, Sf.client)
      @sobject = Restforce::SObject.new({attributes: mash_obj}, Sf.client)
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

  def self.inc_participations(since_date=nil)
    since_date ||=Date.today
    since = since_date.to_date.to_s 
    sobjects = Sf.client.query("select #{FIELDS_SELECT_STR} from Opportunity where Name='NET+ - InCommon Participation' and IsWon = true and CloseDate >= #{since}")      
    build_collection sobjects unless sobjects.blank?
  end

  def self.cert_subscribers(since_date=nil)
    since_date ||=Date.today
    since = since_date.to_date.to_s 
    sobjects = Sf.client.query("select #{FIELDS_SELECT_STR} from Opportunity where Name='NET+ - Certificate Service' and IsWon = true and CloseDate >= #{since}")      
    build_collection sobjects unless sobjects.blank?
  end
end
