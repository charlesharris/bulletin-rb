# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"

require_relative "dummy/config/environment"
require "rails/test_help"

# Load the engine's migrations into the in-memory test database. Running the
# real migration (rather than a hand-maintained schema) keeps the suite honest
# about what `rails db:migrate` actually produces in a host app.
ActiveRecord::Migration.verbose = false
migration_paths = Bulletin::Engine.paths["db/migrate"].existent
ActiveRecord::MigrationContext.new(migration_paths).migrate

module BulletinTestHelpers
  # A JSON-safe request payload of the shape the middleware hands to the store.
  def payload(controller: "invoices", action: "index", warnings: [warning])
    {
      "controller" => controller,
      "action"     => action,
      "path"       => "/#{controller}",
      "request_id" => "req-#{controller}-#{action}",
      "warnings"   => Array(warnings)
    }
  end

  def warning(kind: "n_plus_one_query", base_class: "Invoice",
              associations: ["line_items"], advice: "Add .includes(:line_items)",
              backtrace: ["app/controllers/invoices_controller.rb:5"])
    {
      "kind"         => kind,
      "base_class"   => base_class,
      "associations" => associations,
      "advice"       => advice,
      "backtrace"    => backtrace
    }
  end
end

class ActiveSupport::TestCase
  include BulletinTestHelpers

  # The store and config are process-global; reset between tests so ordering
  # never matters.
  teardown do
    Bulletin::Occurrence.delete_all # children first — the FK to issues is enforced
    Bulletin::Issue.delete_all
    Bulletin.instance_variable_set(:@config, nil)
    Bulletin.reset_store!
  end
end
