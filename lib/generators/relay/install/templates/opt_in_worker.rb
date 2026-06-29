# frozen_string_literal: true

module Relay
  # Records consent in relay's ledger (the source of truth) when a user opts in
  # inside the app — e.g. checks a box at signup. relay is phone-keyed; enqueue
  # this whenever you capture consent. No-ops when relay is unconfigured.
  class OptInWorker
    include Sidekiq::Job
    sidekiq_options queue: "default", retry: 5

    def perform(phone, consent_text = nil, consent_url = nil)
      client = Relay::Client.new
      return unless client.configured?

      client.opt_in(
        phone,
        consent_text: consent_text || Relay.config.default_consent_text,
        consent_url:  consent_url  || Relay.config.default_consent_url
      )
    end
  end
end
