# frozen_string_literal: true

# The gem is published as "bulletin-rb", so Bundler's auto-require looks for
# "bulletin-rb". The real entrypoint is "bulletin" (namespace `Bulletin`); this
# shim bridges the two so `gem "bulletin-rb"` works with no `require:` option.
require "bulletin"
