# frozen_string_literal: true

require "relay-client"
require "faraday"

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.disable_monkey_patching!
  config.order = :random

  # Each example starts from a clean global config.
  config.before { Relay.reset_configuration! }
end
