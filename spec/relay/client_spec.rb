# frozen_string_literal: true

require "faraday"

RSpec.describe Relay::Client do
  let(:config) do
    Relay::Configuration.new.tap do |c|
      c.base_url = "https://relay.test"
      c.api_key = "rly_test_abc"
    end
  end

  # Build a client backed by a Faraday test adapter so no HTTP happens.
  def client_for
    stubs = Faraday::Adapter::Test::Stubs.new
    yield stubs
    conn = Faraday.new { |f| f.adapter(:test, stubs) }
    Relay::Client.new(config: config, connection: conn)
  end

  describe "#configured?" do
    it "reflects the injected config" do
      expect(Relay::Client.new(config: config).configured?).to be(true)
      expect(Relay::Client.new(config: Relay::Configuration.new).configured?).to be(false)
    end
  end

  describe "#send_message" do
    it "returns the parsed body on 200" do
      c = client_for do |stubs|
        stubs.post("/v1/messages") { [200, {}, '{"message_id":"m1","status":"sent"}'] }
      end
      result = c.send_message(to: "+15035550142", body: "hi", idempotency_key: "k1")
      expect(result).to eq("message_id" => "m1", "status" => "sent")
    end

    it "raises OptedOut on 403 opted_out" do
      c = client_for do |stubs|
        stubs.post("/v1/messages") { [403, {}, '{"error":"opted_out"}'] }
      end
      expect { c.send_message(to: "+1", body: "x", idempotency_key: "k") }
        .to raise_error(Relay::Errors::OptedOut)
    end

    it "raises NoConsent on 403 no_consent" do
      c = client_for do |stubs|
        stubs.post("/v1/messages") { [403, {}, '{"error":"no_consent"}'] }
      end
      expect { c.send_message(to: "+1", body: "x", idempotency_key: "k") }
        .to raise_error(Relay::Errors::NoConsent)
    end

    it "raises Unauthorized on 401" do
      c = client_for do |stubs|
        stubs.post("/v1/messages") { [401, {}, ""] }
      end
      expect { c.send_message(to: "+1", body: "x", idempotency_key: "k") }
        .to raise_error(Relay::Errors::Unauthorized)
    end

    it "raises Validation on 422" do
      c = client_for do |stubs|
        stubs.post("/v1/messages") { [422, {}, '{"error":"invalid_phone"}'] }
      end
      expect { c.send_message(to: "bad", body: "x", idempotency_key: "k") }
        .to raise_error(Relay::Errors::Validation, "invalid_phone")
    end

    it "raises SendFailed on 502" do
      c = client_for do |stubs|
        stubs.post("/v1/messages") { [502, {}, '{"error":"send_failed"}'] }
      end
      expect { c.send_message(to: "+1", body: "x", idempotency_key: "k") }
        .to raise_error(Relay::Errors::SendFailed)
    end

    it "raises NotConfigured when unconfigured" do
      unconfigured = Relay::Client.new(config: Relay::Configuration.new)
      expect { unconfigured.send_message(to: "+1", body: "x", idempotency_key: "k") }
        .to raise_error(Relay::Errors::NotConfigured)
    end
  end

  describe "#consent_status" do
    it "returns the parsed body on 200" do
      c = client_for do |stubs|
        stubs.get("/v1/optins/%2B15035550142") { [200, {}, '{"status":"opted_in"}'] }
      end
      expect(c.consent_status("+15035550142")).to eq("status" => "opted_in")
    end

    it "returns nil on 404" do
      c = client_for do |stubs|
        stubs.get("/v1/optins/%2B1") { [404, {}, ""] }
      end
      expect(c.consent_status("+1")).to be_nil
    end

    it "returns nil (not raise) when unconfigured" do
      unconfigured = Relay::Client.new(config: Relay::Configuration.new)
      expect(unconfigured.consent_status("+1")).to be_nil
    end
  end
end
