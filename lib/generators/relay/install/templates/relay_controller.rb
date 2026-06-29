# frozen_string_literal: true

# Receives inbound replies pushed by the relay gateway. Server-to-server,
# HMAC-signed, no session — so it inherits from ActionController::Base directly
# (skips Devise/Pundit/etc.) and disables CSRF. Verify the signature, hand off
# to a worker, and 2xx fast: relay retries non-2xx twice then dead-letters, so
# we never want a slow DB write on this path.
class RelayController < ActionController::Base
  skip_forgery_protection

  def inbound
    body = request.raw_post
    signature = request.headers["X-Relay-Signature"]
    return head(:unauthorized) unless Relay::Webhook.verify(body, signature, secret: Relay.config.webhook_secret)

    payload = JSON.parse(body)
    Relay::InboundMessageWorker.perform_async(
      payload["phone"], payload["body"], payload["message_id"], payload["received_at"]
    )
    head :ok
  rescue JSON::ParserError
    head :bad_request
  end
end
