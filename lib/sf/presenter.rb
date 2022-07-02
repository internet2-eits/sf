# frozen_string_literal: true

module Sf
  class Presenter
    include Sf::Base
    attr_reader :sobject

    def initialize(sobject = nil)
      @sobject = sobject.nil? ? Restforce::SObject.new(sobject_type: 'EventPresenter__c') : sobject
    end

    def method_missing(method_name, *args, &block)
      @sobject.send(method_name, *args, &block)
    end

    def respond_to_missing?(method_name, include_private = false)
      @sobject.respond_to?(method_name, include_private) || super
    end

    def where(args = {})
      where = args.map { |k, v| "#{k} = \'#{v}\'" }.join(' and ')
      sobjects = Sf.client.query("select Id, Name, cms_presenter_id__c from #{class_name} where #{where}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end
  end
end
