# frozen_string_literal: true

# Relay messaging gateway client config. Populated from RELAY_* env vars; blank
# in dev/test → Relay::Client degrades to a no-op so nothing breaks where relay
# isn't configured. Secrets live in AWS Secrets Manager (relay/<app>/prod/*);
# your deploy script should export them as RELAY_* (see README → Deploy).
Relay.configure do |c|
  c.base_url       = ENV["RELAY_BASE_URL"]
  c.api_key        = ENV["RELAY_API_KEY"]
  c.webhook_secret = ENV["RELAY_WEBHOOK_SECRET"]

  # The exact disclosure recorded as consent evidence — shown to the user AND
  # stored on relay's ledger, so the two MUST match.
  # TODO: finalize wording with legal (msg frequency, "msg & data rates may
  # apply", STOP/HELP) and point consent_url at your live /terms page.
  c.default_consent_text = "I agree to receive text messages. Message and data " \
                           "rates may apply. Reply STOP to opt out, HELP for help."
  c.default_consent_url  = "https://example.com/terms"
end
