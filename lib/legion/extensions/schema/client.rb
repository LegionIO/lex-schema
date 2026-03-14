# frozen_string_literal: true

require 'legion/extensions/schema/helpers/constants'
require 'legion/extensions/schema/helpers/causal_relation'
require 'legion/extensions/schema/helpers/world_model'
require 'legion/extensions/schema/runners/schema'

module Legion
  module Extensions
    module Schema
      class Client
        include Runners::Schema

        attr_reader :world_model

        def initialize(world_model: nil, **)
          @world_model = world_model || Helpers::WorldModel.new
        end
      end
    end
  end
end
