# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Extracted Bulletin into its own repository as a standalone, installable gem,
  published as `bulletin-rb` (the namespace stays `Bulletin`; a `lib/bulletin-rb.rb`
  shim preserves `require "bulletin"`).
- Dev/test harness: `test/dummy` Rails app, Minitest suite (fingerprint,
  warning extraction, ActiveRecord store, engine mount), and CI.

## [0.1.0]

### Added
- Initial MVP: Rack middleware inserted inside `Bullet::Rack` that reads
  Bullet's per-request notifications and persists them as fingerprinted issues.
- ActiveRecord store with per-issue occurrence cap, regression reopen, and
  retention pruning.
- Mountable engine with an issues triage UI and an install generator.
