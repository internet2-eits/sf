module Sf
  module Base
    def self.included(base)
      base.extend(ClassMathods)  
    end

    module ClassMathods
      def build_collection(models)
        models.map { |model| new(model) }
      end
    end

  end

end
