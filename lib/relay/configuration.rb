# frozen_string_literal: true

module Relay
  # Framework-agnostic config. In a Rails app the generated initializer populates
  # this from RELAY_* env vars; in plain Ruby call Relay.configure yourself.
  # Blank base_url/api_key → Client#configured? is false and write paths raise
  # NotConfigured while read paths return nil (the no-op degrade).
  class Configuration
    attr_accessor :base_url, :api_key, :webhook_secret,
                  :timeout, :open_timeout,
                  :default_consent_text, :default_consent_url

    def initialize
      @timeout = 15
      @open_timeout = 5
    end

    def configured?
      present?(base_url) && present?(api_key)
    end

    private

    def present?(value)
      !value.nil? && !value.to_s.empty?
    end
  end

  class << self
    def configuration
      @configuration ||= Configuration.new
    end
    alias config configuration

    def configure
      yield(configuration)
    end

    # Test helper — drop any configured state.
    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end
