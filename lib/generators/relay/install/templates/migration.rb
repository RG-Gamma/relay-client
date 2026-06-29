# frozen_string_literal: true

# Additive consent cache on <%= table_name %>. relay's ledger is the source of
# truth; these columns are a local cache so the send UI can gate without a
# round-trip. Keep them in sync via Relay::OptIn/OptOutWorker and inbound events.
class AddRelayMessagingConsentTo<%= table_name.camelize %> < ActiveRecord::Migration<%= migration_version %>
  def change
    add_column :<%= table_name %>, :messaging_consent_status, :string
    add_column :<%= table_name %>, :messaging_consent_channel, :string
    add_column :<%= table_name %>, :messaging_consent_synced_at, :datetime
  end
end
