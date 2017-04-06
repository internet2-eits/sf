require "csv"
class Sf::RegRegistration
  include Sf::Base
  attr_accessor :registration, :zip, :speaker, :sponsor

  FIELDS = ['account_id', 'cc_email', 'city', 'contact_id', 'country',
            'created_at', 'designation', 'email', 'event_code',
            'exclude_directory', 'first_name', 'full_name', 'functional_title',
            'informal_name', 'last_name', 'processed_by', 'processed_at',
            'mobile_number', 'user_entered_organization_name',
            'derived_organization_name', 'phone_number', 'prefix',
            'reg_classes', 'reg_event_id', 'reg_registration_id',
            'rne_private', 'roster_private', 'sponsor_private',
            'co_host_private', 'state', 'status', 'street_address',
            'submitted_at', 'title', 'updated_at', 'version', 'website', 'zip',
            'fax_number', 'check_in_at', 'receipt_id' ]

  FIELDS_SELECT_STR = FIELDS.map{|fd| "#{fd}__c"}.join(', ')
  CKIN_REG_ITEMS_NO_DISP = %w(rwelcome paoi QFIRST)
  CKIN_REG_RATES_NO_DISP = %w(MK20 MOURATE MRATE MINCOM MEARLY GENERAL CRATE CMOU MFEDDISC NMEM MDAY)

  def initialize(reg_registration=nil)
    @reg_registration = reg_registration.nil? ? Restforce::SObject.new(sobject_type: 'RegRegistration__c') : reg_registration
  end

  def method_missing(method_name, *args, &block)
    @reg_registration.send(method_name, *args, &block)
  end

  def respond_to_missing?(method_name, include_private = false)
    @reg_registration.respond_to?(method_name, include_private) || super
  end

  def create_from_registration
    attrs = {}
    self.registration_mapping.each do |reg_attr, sf_reg_attr|
      reg_value = self.registration.send(reg_attr)
      reg_value = reg_value.iso8601 if reg_value.class.eql?(ActiveSupport::TimeWithZone)
      attrs[sf_reg_attr] = reg_value unless reg_value.nil?
    end
    attrs['event_code__c'] = self.registration.event.code
    attrs['reg_event_id__c'] = self.registration.event.sf_event_id
    attrs['processed_at__c'] = Time.now.iso8601
    if self.registration.payment.present? and payment = self.registration.payment
      attrs['payment_method__c'] = payment.payment_method
      attrs['credit_card_type__c'] = payment.card_type
      attrs['charged_amount__c'] = payment.charge_amount
      attrs['paid_amount__c'] = payment.paid_amount
      attrs['credit_card_number__c'] = payment.card_last4
      attrs['payment_reference_id__c'] = payment.pnref
      attrs['bank_authorization_code__c'] = payment.authcode
    end
    if sf_reg_id = Sf.client.create!("RegRegistration__c", attrs)
      self.registration.reg_items.each do |reg_item|
        #TODO: rescue and rollback
        if reg_item.sf_reg_item_id = Sf::RegItem.create_for(reg_item, sf_reg_id)
          reg_item.save
        end
      end
    end
    sf_reg_id
  end

  def update(attrs = {})
    attrs['Id'] = self.Id
    Sf.client.update("RegRegistration__c", attrs)
  end

  def registration_mapping
    {
      'sf_account_id' => 'account_id__c',
      'cc_email' => 'cc_email__c',
      'city' => 'city__c',
      'sf_id' => 'contact_id__c',
      'country' => 'country__c',
      'created_at' => 'created_at__c',
      'designation' => 'designation__c',
      'email' => 'email__c',
      'first_name' => 'first_name__c',
      'full_name' => 'full_name__c',
      'functional_title' => 'functional_title__c',
      'informal_name' => 'informal_name__c',
      'last_name' => 'last_name__c',
      'mobile_number' => 'mobile_number__c',
      'organization_name' => 'user_entered_organization_name__c',
      'phone_number' => 'phone_number__c',
      'fax_number' => 'fax_number__c',
      'prefix' => 'prefix__c',
      'reg_classes' => 'reg_classes__c',
      'id' => 'reg_registration_id__c',
      'rne_private' => 'rne_private__c',
      'roster_private' => 'roster_private__c',
      'co_host_private' => 'co_host_private__c',
      'sponsor_private' => 'sponsor_private__c',
      'state' => 'state__c',
      'status' => 'status__c',
      'street_address' => 'street_address__c',
      'submitted_at' => 'submitted_at__c',
      'title' => 'title__c',
      'updated_at' => 'updated_at__c',
      'version' => 'version__c',
      'website' => 'website__c',
      'zip' => 'zip__c',
      'total' => 'charged_amount__c',
      'processed_by' => 'processed_by__c',
      'processed_at' => 'processed_at__c',
      'receipt_id' => 'receipt_id__c',
      'reference_id' => 'reference_id__c',
      'balance' => 'balance__c',
      'from_ip_address' => 'ip_address__c',
      'sf_reg_event_id' => 'reg_event_id__c'
    }
  end

  def self.all
    build_collection Sf.client.query(
      "SELECT #{Sf::RegRegistration::FIELDS_SELECT_STR}
      FROM RegRegistration__c"
    )
  end

  def self.find(id)
    new Sf.client.find("RegRegistration__c", id)
  end

  def self.find_all_by_event_code(code)
    where_stmt = self.where(event_code__c: code)
    self.query(where_stmt, order_stmt)
  end

  def self.all_processed(code)
    where_stmt = self.where({event_code__c: code, status__c: "processed"})
    order_stmt = self.order_by(last_name__c: "ASC")
    self.query(where_stmt, order_stmt)
  end

  def self.all_for_check_in(code)
    where_stmt = "event_code__c = \'#{code}\' and status__c = \'processed\'"
    order_stmt = self.order_by(last_name__c: "ASC")
    self.query_with_reg_item_codes(where_stmt, order_stmt)
  end

  def self.all_checked_in(code)
    where_stmt = "event_code__c = \'#{code}\' and check_in_at__c != null"
    order_stmt = self.order_by(last_name__c: "ASC")
    self.query_with_reg_item_codes(where_stmt, order_stmt)
  end

  def self.not_checked_in(code)
    where_stmt = "event_code__c = \'#{code}\' and status__c = \'processed\' and check_in_at__c = null"
    order_stmt = self.order_by(last_name__c: "ASC")
    self.query_with_reg_item_codes(where_stmt, order_stmt)
  end

  def self.not_checked_in_a_to_i(code)
    where_stmt = "event_code__c = \'#{code}\' and status__c = \'processed\' and check_in_at__c = null and last_name__c < \'J\'"
    order_stmt = self.order_by(last_name__c: "ASC")
    self.query_with_reg_item_codes(where_stmt, order_stmt)
  end

  def self.not_checked_in_j_to_r(code)
    where_stmt = "event_code__c = \'#{code}\' and status__c = \'processed\' and check_in_at__c = null and last_name__c > \'J\' and last_name__c < \'S\'"
    order_stmt = self.order_by(last_name__c: "ASC")
    self.query_with_reg_item_codes(where_stmt, order_stmt)
  end

  def self.not_checked_in_s_to_z(code)
    where_stmt = "event_code__c = \'#{code}\' and status__c = \'processed\' and check_in_at__c = null and last_name__c > \'S\'"
    order_stmt = self.order_by(last_name__c: "ASC")
    self.query_with_reg_item_codes(where_stmt, order_stmt)
  end

  def self.where(args = {})
    args.map {|k,v| "#{k} = \'#{v}\'"}.join(" and ")
  end

  # order_by(last_name: "ASC")
  def self.order_by(args = {})
    orders = args.map {|k,v| "#{k} #{v}"}.join(" ")
    "ORDER BY #{orders}"
  end

  def self.query_with_reg_item_codes(where_stmt, order_stmt)
    reg_item_select = "select code__c, reg_rate_code__c from reg_items__r"
    sobjects = Sf.client.query("select Id, #{FIELDS_SELECT_STR}, (#{reg_item_select}) from RegRegistration__c where #{where_stmt} #{order_stmt}")
    build_collection sobjects unless sobjects.blank?
  end

  def self.query(where_stmt, order_stmt)
    sobjects = Sf.client.query("select Id, #{FIELDS_SELECT_STR} from RegRegistration__c where #{where_stmt} #{order_stmt}")
    build_collection sobjects unless sobjects.blank?
  end

  def self.attendees_for(event_code, reg_item_code)
    return if event_code.nil? or reg_item_code.nil?
    rr = 'reg_registration_id__r'
    selects = "#{rr}.Id, #{rr}.email__c, #{rr}.last_name__c, #{rr}.first_name__c, #{rr}.account_id__r.Name, #{rr}.derived_organization_name__c, #{rr}.title__c, #{rr}.roster_private__c, #{rr}.LastModifiedDate, #{rr}.CreatedDate, #{rr}.status__c"
    where = "code__c = \'#{reg_item_code}\' and #{rr}.event_code__c = \'#{event_code}\'"
    sobjects = Sf.client.query("select #{selects} from RegItem__c where #{where}")
    build_collection sobjects.map(&:reg_registration_id__r) unless sobjects.blank?
  end

  def self.roster_for(event_code, reg_item_code)
    all_attendees = self.attendees_for(event_code, reg_item_code)
    all_attendees.map!{|a| a unless a.roster_private__c} unless all_attendees.nil?
    all_attendees.compact unless all_attendees.nil?
  end

  def self.attendees_count(event_code, reg_item_code)
    self.attendees_for(event_code, reg_item_code).size
  end

  def self.attendees_for_to_csv(event_code, reg_item_code)
    self.to_csv self.attendees_for(event_code, reg_item_code)
  end

  def self.to_csv(list)
    CSV.generate do |csv|
      list.each do |a|
        csv << [a.email__c, a.last_name__c, a.first_name__c]
      end
    end
  end

  def self.with_speakers_and_sponsors(event_code, attendees)
    speaker_ids = Sf::Session.presenter_ids_by_event_code(event_code)
    sponsor_ids = Sf::Sponsorship.by_event_code(event_code).map(&:sponsor__c)
    attendees.map do |a|
      a.speaker = true if speaker_ids.include?(a.contact_id__c)
      a.sponsor = true if sponsor_ids.include?(a.account_id__c)
      a
    end
  end

end

