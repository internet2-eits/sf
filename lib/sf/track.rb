class Sf::Track
  include Sf::Base
  attr_reader :sobject
  attr_accessor :track

  def initialize(sobject=nil)
    @sobject = sobject.nil? ? Restforce::SObject.new(sobject_type: 'EventTrack__c') : sobject
  end

  def method_missing(method_name, *args, &block)
    @sobject.send(method_name, *args, &block)
  end

  def respond_to_missing?(method_name, include_private = false)
    @sobject.respond_to?(method_name, include_private) || super
  end
end
