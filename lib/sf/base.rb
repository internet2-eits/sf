# frozen_string_literal: true

module Sf
  module Base
    def self.included(base)
      base.extend(ClassMathods)
      def update(args = {})
        unless self.Id.blank?
          params = { 'Id' => self.Id }
          args.map { |k, v| params[k] = v }
          Sf.client.update!(sobject.attributes[:type], params)
        end
      end
    end

    module ClassMathods
      def build_collection(models)
        models.map { |model| new(model) }
      end

      def class_name
        obj = new
        # TODO: migrate it to use obj.sobject, refer Opportunity initialize
        cname = obj.sobject[:sobject_type]
        cname ||= obj.sobject
      end

      def find(id)
        new Sf.client.find(class_name, id)
      end

      def find_by_name(name)
        sobject = where({ Name: name }).first
        find(sobject.Id) unless sobject.blank?
      end

      def find_by(args = {})
        sobject = where(args).first
        find(sobject.Id) unless sobject.blank?
      end

      def where(args = {})
        where = args.map { |k, v| "#{k} = \'#{v}\'" }.join(' and ')
        sobjects = Sf.client.query("select Id, Name from #{class_name} where #{where}")
        sobjects.blank? ? [] : build_collection(sobjects)
      end
    end
  end
end
