# frozen_string_literal: true

module Sf
  class Session
    include Sf::Base
    attr_reader :sobject
    attr_accessor :proposal

    def initialize(sobject = nil)
      @sobject = sobject.nil? ? Restforce::SObject.new(sobject_type: 'EventSession__c') : sobject
    end

    def method_missing(method_name, *args, &block)
      @sobject.send(method_name, *args, &block)
    end

    def respond_to_missing?(method_name, include_private = false)
      @sobject.respond_to?(method_name, include_private) || super
    end

    def create_from_proposal
      Sf.client.create!('EventSession__c', proposal_attrs)
    end

    def proposal_attrs
      sf_event = Sf::RegEvent.find_by_code(proposal.meeting_config.event_code)
      attrs = {}
      attrs['event__c'] = sf_event.Id
      # attrs['Name'] = self.proposal.session_title[0..79]
      attrs['title__c'] = proposal.session_title
      attrs['abstract__c'] = proposal.abstract
      attrs['cms_proposal_id__c'] = proposal.id
      attrs['submitter_email__c'] = proposal.submitter_email
      attrs['submitter_phone__c'] = proposal.submitter_phone
      attrs['cms_proposal_id__c'] = proposal.id
      if session_type_id = proposal.session_type_id
        sf_session_type = Sf::SessionType.find_by(reg_event__c: sf_event.Id, cms_session_type_id__c: session_type_id)
        attrs['session_type__c'] = sf_session_type.Id unless sf_session_type.blank?
      end
      if primary_track_id = proposal.primary_track_id
        sf_primary_track = Sf::Track.find_by(reg_event_id__c: sf_event.Id, cms_track_id__c: primary_track_id)
        attrs['primary_track_id__c'] = sf_primary_track.Id unless sf_primary_track.blank?
      end
      if secondary_track_id = proposal.secondary_track_id
        sf_secondary_track = Sf::Track.find_by(reg_event_id__c: sf_event.Id, cms_track_id__c: secondary_track_id)
        attrs['secondary_track_id__c'] = sf_secondary_track.Id unless sf_secondary_track.blank?
      end
      attrs['timestamp__c'] = Time.now.iso8601
      meeting = proposal.meeting_config.meeting
      attrs['cms_meeting_id__c'] = meeting.id if meeting.present?
      attrs
    end

    def timestamp
      timestamp__c.try(:to_datetime)
    end

    def ready_to_publish?
      required_attrs = %w[title__c start_time__c date__c end_time__c]
      ready = true
      required_attrs.each do |attr|
        if send(attr).blank?
          ready = false
          break
        end
      end
      ready
    end

    def <=>(other)
      if start_time__c.present? && other.start_time__c.present?
        start_time__c <=> other.start_time__c
      else
        0
      end
    end

    def self.by_event_code(code)
      event = Sf::RegEvent.find_by(code__c: code)
      where(event__c: event.Id) unless event.blank?
    end

    def self.presenters_by_event_code(code)
      event = Sf::RegEvent.find_by(code__c: code)
      sobjects = Sf.client.query("select Id, cms_session_id__c, (select Id, contact_id__c from Event_Presenters__r)
                               from EventSession__c where event__c = \'#{event.Id}\'")
      sobjects.blank? ? [] : build_collection(sobjects)
    end

    def self.track_presenters_by_event_code(code)
      event = Sf::RegEvent.find_by(code__c: code)
      sobjects = Sf.client.query("select Id, cms_session_id__c, session_type__r.Name, (select Id, contact_id__c from Event_Presenters__r)
                               from EventSession__c where session_type__r.Name = 'Track Session' and event__c = \'#{event.Id}\'")
      sobjects.blank? ? [] : build_collection(sobjects)
    end

    def self.presenter_ids_by_event_code(code)
      track_presenters_by_event_code(code).map do |s|
        s.Event_Presenters__r.map(&:contact_id__c) unless s.Event_Presenters__r.blank?
      end.flatten.uniq.compact
    end

    def self.unpublished_by_event_code(code)
      event = Sf::RegEvent.find_by(code__c: code)
      where(event__c: event.Id, cms_session_id__c: '') unless event.blank?
    end

    def self.updated_auto_publish_sessions(code)
      event = Sf::RegEvent.find_by(code__c: code)
      rubyuser = Sf.client.options[:username].split('@')[0]
      where_stmt = "event__c = \'#{event.Id}\' and auto_publish__c = true and LastModifiedBy.Name != \'#{rubyuser}\'"
      query(where_stmt)
    end

    def self.query(where_stmt)
      sobjects = Sf.client.query("select Id, Name, title__c, primary_track_id__r.Name,
                               session_type__r.Name, start_time__c, room_id__r.Name,
                               cms_session_id__c, timestamp__c, date__c, end_time__c, auto_publish__c, LastModifiedBy.Name
                               from EventSession__c where #{where_stmt}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end

    def self.where(args = {})
      where = args.map { |k, v| "#{k} = \'#{v}\'" }.join(' and ')
      sobjects = Sf.client.query("select Id, Name, title__c, primary_track_id__r.Name,
                               session_type__r.Name, start_time__c, room_id__r.Name,
                               cms_session_id__c, timestamp__c, date__c, end_time__c, auto_publish__c
                               from EventSession__c where #{where}")
      sobjects.blank? ? [] : build_collection(sobjects)
    end
  end
end
