class Sf::RegItem
  include Sf::Base
  attr_accessor :reg_item

  def initialize(reg_item=nil)
    @reg_item = reg_item.nil? ? Restforce::SObject.new(sobject_type: 'RegItem__c') : reg_item
  end

  def self.class_name
    "RegItem__c"
  end

  def method_missing(method_name, *args, &block)
    @reg_item.send(method_name, *args, &block)
  end

  def respond_to_missing?(method_name, include_private = false)
    @reg_item.respond_to?(method_name, include_private) || super
  end

  def create_from_reg_item_for(sf_reg_id)
    attrs = {}
    self.reg_item_mapping.each do |reg_item_attr, sf_reg_item_attr|
      reg_item_value = self.reg_item.send(reg_item_attr)
      reg_item_value = reg_item_value.iso8601 if reg_item_value.class.eql?(ActiveSupport::TimeWithZone)
      attrs[sf_reg_item_attr] = reg_item_value unless reg_item_value.nil?
    end
    attrs['reg_registration_id__c'] = sf_reg_id
    attrs['Contact__c'] = self.reg_item.send(:sf_contact_id)
    Sf.client.create!("RegItem__c", attrs)
  end
  def reg_item_mapping
    {
      'code'                 => 'code__c',
      'comp_code'            => 'comp_code__c',
      'charged_amount'       => 'charged_amount__c',
      'item_type'            => 'item_type__c',
      'note'                 => 'note__c',
      'reg_class_used'       => 'reg_class_used__c',
      'id'                   => 'reg_item_id__c',
      'reg_rate_code'        => 'reg_rate_code__c',
      'reg_rate_description' => 'reg_rate_description__c',
      'reg_rate_id'          => 'reg_rate_id__c',
      'seqn'                 => 'seqn__c',
      'sf_reg_meeting_id'    => 'reg_meeting_id__c',
      'sf_reg_option_id'     => 'reg_option_id__c',
      'response'	     => 'response__c',
      'created_at'           => 'created_at__c'
    }
  end

  def self.create_for(reg_item, sf_reg_id)
    sf_reg_item = self.new(reg_item)
    sf_reg_item.create_from_reg_item_for(sf_reg_id)
  end
end
