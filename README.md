# relay-client

Ruby client + Rails generator for the **[relay](https://github.com/RG-Gamma/relay)**
messaging gateway (consent-gated RCS/SMS on AWS End User Messaging).

relay is the consent ledger and the only path to AWS EUM. Apps never touch EUM
directly — they call relay, which checks consent on **every** send (no bypass).
This gem is the standard way to integrate a Rails app, extracted from the proven
niteowl integration so every app follows the same pattern.

## What you get

- **`Relay::Client`** — Faraday HTTP client for the relay API.
- **`Relay::Errors`** — typed errors; the consent ones (`NoConsent`, `OptedOut`)
  are designed to drive a send UI.
- **`Relay::Webhook`** — HMAC-SHA256 verifier for inbound webhook deliveries.
- **`rails g relay:install`** — scaffolds the app-owned glue (initializer,
  inbound webhook controller, Sidekiq workers, consent migration, route).

**The split that keeps it clean:** the gem owns the *stable* surface (client,
errors, signature verification). The generator scaffolds the *app-specific*
surface with `TODO:` markers — how an inbound reply maps to your conversation
model, and which table caches consent. You only write what's genuinely yours.

## Install

```ruby
# Gemfile
gem "relay-client", github: "RG-Gamma/relay-client"
```

```bash
bundle install
bin/rails g relay:install --consent-model=guest   # defaults to "user"
bin/rails db:migrate
```

## Configure

The generated `config/initializers/relay.rb` reads `RELAY_*` env vars. Blank in
dev/test → the client degrades to a no-op, so nothing breaks where relay isn't
configured.

| Env var | Source |
|---|---|
| `RELAY_BASE_URL` | the instance's API endpoint (`terraform output api_endpoint`) |
| `RELAY_API_KEY` | Secrets Manager `relay/<app>/prod/api-key` |
| `RELAY_WEBHOOK_SECRET` | Secrets Manager `relay/<app>/prod/webhook-secret` |

You can also configure directly (plain Ruby, no Rails):

```ruby
Relay.configure do |c|
  c.base_url       = ENV["RELAY_BASE_URL"]
  c.api_key        = ENV["RELAY_API_KEY"]
  c.webhook_secret = ENV["RELAY_WEBHOOK_SECRET"]
end
```

## Use

```ruby
client = Relay::Client.new

# Send — consent is enforced server-side; refusals raise.
begin
  client.send_message(to: "+15035550142", body: "Your table is ready",
                      idempotency_key: "evt-#{event.id}")
rescue Relay::Errors::NoConsent, Relay::Errors::OptedOut => e
  # gate the UI: this phone can't be messaged
end

# Consent lifecycle (enqueue from your domain code)
Relay::OptInWorker.perform_async(phone)   # when you capture consent
Relay::OptOutWorker.perform_async(phone)  # in-app "do not contact"

# Advisory reads (nil when unconfigured / unknown)
client.consent_status("+15035550142")     # => {"status"=>"opted_in", ...}
client.get_messages("+15035550142")       # conversation history
```

### Inbound replies

relay POSTs inbound replies to your instance's `app_webhook_url`. The generated
`RelayController#inbound` verifies the signature and hands off to
`Relay::InboundMessageWorker` — **implement its `TODO`** to route the reply into
your conversation model (idempotent on `relay_message_id`). Point the relay
instance's `app_webhook_url` at `https://<your-host>/relay/inbound`.

STOP/START/HELP never reach your webhook — relay mirrors those into its ledger
and AWS auto-replies.

## Deploy

Your deploy script must export the `RELAY_*` env vars from Secrets Manager.
relay runs in **us-east-1**; if your app runs elsewhere, read the secrets
cross-region (the niteowl `deploy.sh` does exactly this).

## API contract

Full request/response detail lives in the relay repo:
[`docs/api.md`](https://github.com/RG-Gamma/relay/blob/main/docs/api.md). Summary:

| Endpoint | Purpose |
|---|---|
| `POST /v1/messages` | send (auth; consent-checked) |
| `POST /v1/optins` | record consent (public, CORS-locked) |
| `POST /v1/optouts` | in-app opt-out (auth) |
| `GET /v1/optins/{phone}` | consent state (auth) |
| `GET /v1/conversations/{phone}` | history (auth) |
| inbound webhook | HMAC-signed POST to your `app_webhook_url` |

## Development

```bash
bundle install
bundle exec rspec
bundle exec rubocop
```

The Rails generator is exercised manually against a host app (no dummy app in
this repo yet).
