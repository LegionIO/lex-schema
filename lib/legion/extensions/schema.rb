# frozen_string_literal: true

require 'legion/extensions/schema/version'
require 'legion/extensions/schema/helpers/constants'
require 'legion/extensions/schema/helpers/causal_relation'
require 'legion/extensions/schema/helpers/world_model'
require 'legion/extensions/schema/runners/schema'
require 'legion/extensions/schema/client'

module Legion
  module Extensions
    module Schema
      extend Legion::Extensions::Core if Legion::Extensions.const_defined?(:Core)
    end
  end
end
