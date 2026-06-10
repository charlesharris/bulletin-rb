# frozen_string_literal: true

require "test_helper"

module Bulletin
  class FingerprintTest < ActiveSupport::TestCase
    def fp(**overrides)
      Fingerprint.for(**{
        kind: "n_plus_one_query",
        base_class: "Invoice",
        associations: ["line_items"],
        controller: "invoices",
        action: "index"
      }.merge(overrides))
    end

    test "is deterministic for identical inputs" do
      assert_equal fp, fp
    end

    test "is a hex SHA-256 digest" do
      assert_match(/\A[0-9a-f]{64}\z/, fp)
    end

    test "ignores association order" do
      a = fp(associations: %w[a b])
      b = fp(associations: %w[b a])
      assert_equal a, b
    end

    test "differs on kind" do
      refute_equal fp(kind: "n_plus_one_query"), fp(kind: "unused_eager_loading")
    end

    test "differs on endpoint" do
      refute_equal fp(action: "index"), fp(action: "show")
    end

    test "treats symbol and string associations alike" do
      assert_equal fp(associations: [:line_items]), fp(associations: ["line_items"])
    end
  end
end
