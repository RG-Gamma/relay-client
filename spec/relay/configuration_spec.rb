# frozen_string_literal: true

RSpec.describe Relay::Configuration do
  it "yields the global configuration to configure" do
    Relay.configure do |c|
      c.base_url = "https://relay.test"
      c.api_key = "rly_test_abc"
    end

    expect(Relay.config.base_url).to eq("https://relay.test")
    expect(Relay.config.api_key).to eq("rly_test_abc")
  end

  it "defaults the timeouts" do
    expect(Relay.config.timeout).to eq(15)
    expect(Relay.config.open_timeout).to eq(5)
  end

  describe "#configured?" do
    it "is true only when base_url and api_key are both present" do
      expect(Relay.config.configured?).to be(false)

      Relay.config.base_url = "https://relay.test"
      expect(Relay.config.configured?).to be(false)

      Relay.config.api_key = "rly_test_abc"
      expect(Relay.config.configured?).to be(true)
    end

    it "treats empty strings as unconfigured" do
      Relay.config.base_url = ""
      Relay.config.api_key = ""
      expect(Relay.config.configured?).to be(false)
    end
  end
end
