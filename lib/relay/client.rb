# frozen_string_literal: true

require "json"
require "cgi"
require "faraday"

module Relay
  # HTTP client for the relay messaging gateway. Relay is phone-keyed and
  # consent-gated: every send is checked against relay's ledger server-side, so
  # this client surfaces consent refusals (403) as typed errors a send UI can
  # act on.
  #
  # Write paths (send_message, opt_in, opt_out) raise Relay::Errors subclasses
  # so callers apply policy. Read paths (consent_status, get_messages) return nil
  # when relay is unconfigured or has no record — they're advisory.
  #
  # Extracted from the niteowl integration; the only change is config injection
  # (Relay.config instead of Rails.application.config.relay) so it runs anywhere.
  class Client
    # config:     a Relay::Configuration (defaults to the global one)
    # connection: inject a Faraday connection in tests; built from config if nil
    def initialize(config: Relay.config, connection: nil)
      @config = config
      @connection = connection
    end

    def configured?
      present?(@config.base_url) && present?(@config.api_key)
    end

    # POST /v1/messages — returns the parsed body
    # ({"message_id","eum_message_id","status",["idempotent_replay"]}).
    def send_message(to:, body:, idempotency_key:, message_type: "TRANSACTIONAL", channel: "auto")
      post("/v1/messages", {
             to: to, body: body, message_type: message_type,
             channel: channel, idempotency_key: idempotency_key
           })
    end

    # POST /v1/optins — record consent (public endpoint; honeypot left blank).
    def opt_in(phone, consent_text:, consent_url:)
      post("/v1/optins", {
             phone: phone, consent: true,
             consent_text: consent_text, consent_url: consent_url, website: ""
           })
    end

    # POST /v1/optouts — suppress a phone from inside the app.
    def opt_out(phone, reason:)
      post("/v1/optouts", { phone: phone, reason: reason })
    end

    # GET /v1/optins/{phone} — consent state, or nil if unconfigured / 404.
    def consent_status(phone)
      get("/v1/optins/#{CGI.escape(phone)}")
    rescue Errors::NotConfigured
      nil
    end

    # GET /v1/conversations/{phone} — message history, or nil if unconfigured.
    def get_messages(phone, limit: 50)
      get("/v1/conversations/#{CGI.escape(phone)}?limit=#{limit.to_i}")
    rescue Errors::NotConfigured
      nil
    end

    private

    def present?(value)
      !value.nil? && !value.to_s.empty?
    end

    def post(path, payload)
      raise Errors::NotConfigured, "relay base_url/api_key not set" unless configured?

      response = connection.post(path) do |req|
        req.headers["Content-Type"] = "application/json"
        req.body = payload.to_json
      end
      handle(response)
    rescue Faraday::Error => e
      raise Errors::Transport, "relay request failed: #{e.message}"
    end

    def get(path)
      raise Errors::NotConfigured, "relay base_url/api_key not set" unless configured?

      response = connection.get(path)
      return nil if response.status == 404

      handle(response)
    rescue Faraday::Error => e
      raise Errors::Transport, "relay request failed: #{e.message}"
    end

    # Parse a 2xx body, otherwise map relay's status + error code to a typed error.
    def handle(response)
      return parse(response.body) if response.success?

      error = (parse(response.body) || {})["error"]
      case response.status
      when 401 then raise Errors::Unauthorized, "relay rejected the API key"
      when 403 then raise consent_error(error)
      when 422 then raise Errors::Validation, error || "validation failed"
      when 502 then raise Errors::SendFailed, error || "send failed"
      else raise Errors::Transport, "relay returned #{response.status}"
      end
    end

    def consent_error(error)
      return Errors::OptedOut.new("phone has opted out") if error == "opted_out"

      Errors::NoConsent.new("phone has not opted in")
    end

    def parse(body)
      return nil if body.nil? || body.empty?

      JSON.parse(body)
    rescue JSON::ParserError
      nil
    end

    def connection
      @connection ||= Faraday.new(url: @config.base_url) do |f|
        f.options.timeout = @config.timeout
        f.options.open_timeout = @config.open_timeout
        f.headers["X-Relay-Key"] = @config.api_key
        f.adapter Faraday.default_adapter
      end
    end
  end
end
