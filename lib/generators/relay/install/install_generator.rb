# frozen_string_literal: true

require "rails/generators"
require "rails/generators/migration"

module Relay
  module Generators
    # `rails g relay:install [--consent-model=guest]`
    #
    # Copies the app-OWNED glue: the ENV-backed initializer, the inbound webhook
    # controller, Sidekiq workers, an additive consent migration, and the route.
    # The generated files carry TODO markers for the two app-specific decisions
    # (how an inbound reply maps to your conversation model, which table caches
    # consent). The stable bits — Client/Errors/Webhook — stay in the gem.
    class InstallGenerator < Rails::Generators::Base
      include Rails::Generators::Migration

      source_root File.expand_path("templates", __dir__)

      class_option :consent_model, type: :string, default: "user",
                                   desc: "Model whose table caches consent columns (e.g. guest)"

      # Required by Rails::Generators::Migration to timestamp the migration.
      def self.next_migration_number(_dir)
        Time.now.utc.strftime("%Y%m%d%H%M%S")
      end

      def copy_initializer
        template "initializer.rb", "config/initializers/relay.rb"
      end

      def copy_controller
        template "relay_controller.rb", "app/controllers/relay_controller.rb"
      end

      def copy_workers
        template "inbound_message_worker.rb", "app/workers/relay/inbound_message_worker.rb"
        template "opt_in_worker.rb", "app/workers/relay/opt_in_worker.rb"
        template "opt_out_worker.rb", "app/workers/relay/opt_out_worker.rb"
      end

      def create_consent_migration
        migration_template "migration.rb",
                           "db/migrate/add_relay_messaging_consent_to_#{table_name}.rb"
      end

      def add_inbound_route
        route %(post "relay/inbound" => "relay#inbound")
      end

      def print_post_install
        readme "POST_INSTALL.txt"
      end

      private

      def table_name
        options[:consent_model].tableize
      end

      def migration_version
        "[#{ActiveRecord::VERSION::MAJOR}.#{ActiveRecord::VERSION::MINOR}]"
      end
    end
  end
end
