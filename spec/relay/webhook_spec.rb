# frozen_string_literal: true

require "openssl"

RSpec.describe Relay::Webhook do
  let(:secret) { "whsec_test" }
  let(:body) { '{"phone":"+15035550142","body":"hi","message_id":"m1"}' }
  let(:signature) { OpenSSL::HMAC.hexdigest("SHA256", secret, body) }

  describe ".verify" do
    it "accepts a correct signature" do
      expect(Relay::Webhook.verify(body, signature, secret: secret)).to be(true)
    end

    it "rejects a tampered body" do
      expect(Relay::Webhook.verify("#{body} ", signature, secret: secret)).to be(false)
    end

    it "rejects a wrong signature" do
      expect(Relay::Webhook.verify(body, "deadbeef", secret: secret)).to be(false)
    end

    it "rejects a blank signature" do
      expect(Relay::Webhook.verify(body, nil, secret: secret)).to be(false)
      expect(Relay::Webhook.verify(body, "", secret: secret)).to be(false)
    end

    it "rejects when the secret is blank" do
      expect(Relay::Webhook.verify(body, signature, secret: nil)).to be(false)
      expect(Relay::Webhook.verify(body, signature, secret: "")).to be(false)
    end
  end

  describe ".secure_compare" do
    it "is false on length mismatch" do
      expect(Relay::Webhook.secure_compare("abc", "abcd")).to be(false)
    end
  end
end
