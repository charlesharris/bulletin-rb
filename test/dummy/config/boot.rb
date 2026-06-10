# frozen_string_literal: true

# Point Bundler at the gem's own Gemfile (repo root), three levels up.
ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../../../../Gemfile", __dir__)

require "bundler/setup"
