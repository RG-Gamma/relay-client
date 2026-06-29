# frozen_string_literal: true

require "openssl"

module Relay
  # Verifies the HMAC-SHA256 signature relay puts on inbound webhook deliveries
  # (header X-Relay-Signature = HMAC-SHA256(raw_body) with the per-app webhook
  # secret). Framework-agnostic so the generated controller — or any rack app —
  # can call it. Constant-time compare, no ActiveSupport dependency.
  module Webhook
    module_function

    # body:      the EXACT raw request body bytes (not a re-serialized hash)
    # signature: the X-Relay-Signature header value
    # secret:    relay/<app>/prod/webhook-secret
    def verify(body, signature, secret:)
      return false if blank?(secret) || blank?(signature)

      expected = OpenSSL::HMAC.hexdigest("SHA256", secret, body.to_s)
      secure_compare(expected, signature.to_s)
    end

    def blank?(value)
      value.nil? || value.to_s.empty?
    end

    # Constant-time string comparison (returns false on length mismatch, same as
    # ActiveSupport::SecurityUtils.secure_compare).
    def secure_compare(left, right)
      return false unless left.bytesize == right.bytesize

      result = 0
      left.bytes.zip(right.bytes) { |a, b| result |= a ^ b }
      result.zero?
    end
  end
end
