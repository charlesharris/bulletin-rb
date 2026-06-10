# frozen_string_literal: true

require_relative "lib/bulletin/version"

Gem::Specification.new do |spec|
  # Published as "bulletin-rb" — the bare "bulletin" name is taken on RubyGems.
  # The Ruby namespace stays `Bulletin` and the entrypoint stays `require "bulletin"`
  # (a lib/bulletin-rb.rb shim makes Bundler's auto-require work too).
  spec.name        = "bulletin-rb"
  spec.version     = Bulletin::VERSION
  spec.authors     = ["Charles Harris"]
  spec.email       = ["charris000@gmail.com"]

  spec.summary     = "A mountable UI that gives Bullet a memory."
  spec.description  = "Bulletin persists, fingerprints, and triages the N+1 / unused-eager-loading / " \
                      "counter-cache warnings that Bullet detects, and exposes them through a mountable " \
                      "Rails engine — Flipper UI / PgHero style, with a Sentry-style issue model."
  spec.homepage    = "https://github.com/charlesharris/bulletin-rb"
  spec.license     = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"]   = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir[
    "lib/**/*",
    "app/**/*",
    "config/**/*",
    "db/**/*",
    "README.md",
    "CHANGELOG.md",
    "MIT-LICENSE"
  ]
  spec.require_paths = ["lib"]

  spec.add_dependency "bullet", ">= 7.0"
  spec.add_dependency "rails", ">= 7.1"
end
