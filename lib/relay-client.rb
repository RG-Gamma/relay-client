# frozen_string_literal: true

# Umbrella require. `require "relay-client"` (Bundler's default for this gem)
# pulls in the whole client. The Rails generator (rails g relay:install) is
# autoloaded by Rails from lib/generators and is not required here.
require "relay/version"
require "relay/errors"
require "relay/configuration"
require "relay/webhook"
require "relay/client"

module Relay
end
