# frozen_string_literal: true

module Relay
  # Lands an inbound reply pushed by the relay gateway. Runs off the request
  # path so the controller can 2xx fast. relay may retry a delivery, so this
  # MUST be idempotent on `relay_message_id`.
  #
  # This is app-OWNED glue: only you know how a phone maps to a record and where
  # a message thread lives. Fill in the routing below.
  class InboundMessageWorker
    include Sidekiq::Job
    sidekiq_options queue: "default", retry: 5

    def perform(phone, body, relay_message_id, received_at)
      # TODO: route the inbound reply for YOUR app, idempotently:
      #   1. find the record for `phone` (e.g. Guest.find_by(phone: phone))
      #   2. dedupe on `relay_message_id` (relay can redeliver) — skip if seen
      #   3. append `body` to that record's conversation/thread, stamping
      #      `received_at` and `relay_message_id`
      #   4. fire any downstream hooks (notifications, rescoring, etc.)
      #
      # STOP/START/HELP never arrive here — relay mirrors those into its ledger
      # and AWS auto-replies. This worker only sees real guest replies.
      raise NotImplementedError,
            "Relay::InboundMessageWorker#perform — route the inbound reply to your conversation model"
    end
  end
end
