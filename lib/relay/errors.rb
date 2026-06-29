# frozen_string_literal: true

module Relay
  # Typed errors from Relay::Client. Callers rescue Relay::Errors::Base broadly,
  # or a subclass for UX — the consent ones (NoConsent/OptedOut) are meant to
  # drive a send UI. Extracted verbatim from the niteowl integration.
  module Errors
    class Base < StandardError; end

    # Relay isn't configured (no base_url/api_key) — the client short-circuits.
    class NotConfigured < Base; end

    # 401 — bad/missing X-Relay-Key (a deploy/config problem, not user-facing).
    class Unauthorized < Base; end

    # 403 {"error":"no_consent"} — the phone has never opted in.
    class NoConsent < Base; end

    # 403 {"error":"opted_out"} — the phone opted out (STOP or in-app).
    class OptedOut < Base; end

    # 422 — validation (invalid phone/body/channel/message_type/idempotency_key).
    class Validation < Base; end

    # 502 — relay reached AWS EUM but the send failed downstream.
    class SendFailed < Base; end

    # Network failure / non-JSON / unexpected status.
    class Transport < Base; end
  end
end
