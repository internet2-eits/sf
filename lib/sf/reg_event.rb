class Sf::RegEvent
  include Sf::Base
  attr_accessor :reg_event

  FIELDS = ['Id', 'code__c', 'start_date__c', 'end_date__c', 'max_attendees__c',
            'early_rate_deadline__c', 'regular_rate_deadline__c', 'cancellation_deadline__c']
  FIELDS_SELECT_STR = FIELDS.join(', ')
  def initialize(reg_event=nil)
    @reg_event = reg_event.nil? ? Restforce::SObject.new(sobject_type: 'RegEvent__c') : reg_event
  end

  def method_missing(method_name, *args, &block)
    @reg_event.send(method_name, *args, &block)
  end

  def respond_to_missing?(method_name, include_private = false)
    @reg_event.respond_to?(method_name, include_private) || super
  end

  def create_from_event
    attrs = {}
    self.event_mapping.each do |event_attr, sf_event_attr|
      reg_event_value = self.reg_event.send(event_attr)
      reg_event_value = reg_event_value.iso8601 if reg_event_value.class.eql?(ActiveSupport::TimeWithZone)
      attrs[sf_event_attr] = reg_event_value unless reg_event_value.nil?
    end
    Sf.client.create("RegEvent__c", attrs)
  end

  def update(attrs = {})
    attrs['Id'] = self.Id
    Sf.client.update("RegEvent__c", attrs)  
  end

  def event_mapping
    {
      'code' => 'code__c',
      'start_date' => 'start_date__c',
      'end_date' => 'end_date__c',
      'early_rate_deadline' => 'early_rate_deadline__c',
      'regular_rate_deadline' => 'regular_rate_deadline__c',
      'cancellation_deadline' => 'cancellation_deadline__c',
      'registration_closes_at' => 'registration_closes_at__c',
      'registration_opens_at' => 'registration_opens_at__c',
      'title' => 'title__c',
      'description' => 'description__c',
      'max_attendees' => 'max_attendees__c',
      'event_home_url' => 'event_home_url__c',
      'status' => 'status__c',
      'updated_at' => 'updated_at__c',
      'id' => 'reg_event_id__c'
    }
  end

  def self.find(id)
    new Sf.client.find("RegEvent__c", id)  
  end

  def self.find_by_code(code)
    where({code__c: code}).first
  end

  def self.where(args = {})
    where = args.map {|k,v| "#{k} = \'#{v}\'"}.join(" and ")
    sobjects = Sf.client.query("select #{FIELDS_SELECT_STR} from RegEvent__c where #{where}")
    build_collection sobjects unless sobjects.blank?
  end
end

