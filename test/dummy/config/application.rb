# frozen_string_literal: true

require_relative "boot"

require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "active_job/railtie"

require "bullet"
# Bullet must be enabled before its railtie inserts Bullet::Rack, so that the
# engine's `bulletin.middleware` initializer has something to insert after.
Bullet.enable = true

require "bulletin"

module Dummy
  class Application < Rails::Application
    config.load_defaults "#{Rails::VERSION::MAJOR}.#{Rails::VERSION::MINOR}".to_f

    config.eager_load = false
    config.consider_all_requests_local = true

    # The suite loads the engine's migrations explicitly (see test_helper.rb),
    # so skip Rails' auto schema maintenance — it otherwise double-counts the
    # engine migration path and aborts with "Multiple migrations have the name".
    config.active_record.maintain_test_schema = false
    config.secret_key_base = "bulletin-dummy-secret-key-base"
    config.active_support.report_deprecations = false

    # Keep boot quiet and self-contained — no asset pipeline, no host app code.
    config.logger = Logger.new(IO::NULL)
    config.action_controller.logger = nil
  end
end
