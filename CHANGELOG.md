# Changelog

## 0.1.0 (unreleased)

- Initial extraction from the niteowl relay integration.
- `Relay::Client` (Faraday), `Relay::Errors`, `Relay::Webhook` HMAC verifier.
- `Relay.configure` framework-agnostic configuration.
- `rails g relay:install` generator: initializer, inbound webhook controller,
  Sidekiq workers (inbound/opt-in/opt-out), additive consent migration, route.
