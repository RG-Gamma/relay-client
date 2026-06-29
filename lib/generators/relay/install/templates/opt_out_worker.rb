# frozen_string_literal: true

module Relay
  # Suppresses a phone in relay's ledger when a user opts out inside the app
  # (instead of texting STOP) — e.g. a "do not contact" toggle. No-ops when
  # relay is unconfigured.
  class OptOutWorker
    include Sidekiq::Job
    sidekiq_options queue: "default", retry: 5

    def perform(phone, reason = "user disabled texts in app")
      client = Relay::Client.new
      return unless client.configured?

      client.opt_out(phone, reason: reason)
    end
  end
end
