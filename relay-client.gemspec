# frozen_string_literal: true

require_relative "lib/relay/version"

Gem::Specification.new do |spec|
  spec.name        = "relay-client"
  spec.version     = Relay::VERSION
  spec.authors     = ["RG Gamma"]
  spec.summary     = "Ruby client + Rails generator for the relay messaging gateway"
  spec.description = "Consent-gated RCS/SMS client for the relay gateway (AWS End " \
                     "User Messaging). Ships a Faraday client, typed errors, an " \
                     "HMAC webhook verifier, and a `rails g relay:install` generator " \
                     "that scaffolds the app-side glue."
  spec.homepage    = "https://github.com/RG-Gamma/relay-client"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  # Private gem — guard against an accidental push to rubygems.org.
  spec.metadata["allowed_push_host"] = "https://example.invalid"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*", "README.md", "CHANGELOG.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", ">= 2.0"
end
