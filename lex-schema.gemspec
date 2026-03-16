# frozen_string_literal: true

require_relative 'lib/legion/extensions/schema/version'

Gem::Specification.new do |spec|
  spec.name          = 'lex-schema'
  spec.version       = Legion::Extensions::Schema::VERSION
  spec.authors       = ['Matthew Iverson']
  spec.email         = ['matt@legionIO.com']
  spec.summary       = 'Internal world model and causal reasoning for LegionIO cognitive agents'
  spec.description   = 'Builds and maintains causal schemas — structured models of how things work, enabling explanation and counterfactual reasoning'
  spec.homepage      = 'https://github.com/LegionIO/lex-schema'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.4'

  spec.files = Dir['lib/**/*']
  spec.require_paths = ['lib']

  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.add_development_dependency 'legion-gaia'
end
