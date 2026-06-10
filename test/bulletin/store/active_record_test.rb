# frozen_string_literal: true

require "test_helper"

module Bulletin
  module Store
    class ActiveRecordTest < ActiveSupport::TestCase
      setup { @store = ActiveRecord.new }

      test "records a warning as one issue with one occurrence" do
        @store.record(payload)

        issue = Issue.sole
        assert_equal "n_plus_one_query", issue.kind
        assert_equal "Invoice", issue.base_class
        assert_equal %w[line_items], issue.associations
        assert_equal "invoices#index", issue.endpoint
        assert_equal 1, issue.occurrence_count
        assert_equal 1, issue.occurrences.count
        assert issue.first_seen_at
        assert issue.last_seen_at
      end

      test "deduplicates by fingerprint and bumps the count" do
        2.times { @store.record(payload) }

        issue = Issue.sole
        assert_equal 2, issue.occurrence_count
        assert_equal 2, issue.occurrences.count
      end

      test "a different endpoint is a distinct issue" do
        @store.record(payload(action: "index"))
        @store.record(payload(action: "show"))

        assert_equal 2, Issue.count
      end

      test "reopens a resolved issue when it recurs" do
        @store.record(payload)
        Issue.sole.resolve!
        assert Issue.sole.resolved?

        @store.record(payload)

        issue = Issue.sole
        assert issue.active?
        assert_nil issue.resolved_at
        assert_equal 2, issue.occurrence_count
      end

      test "caps occurrences per issue" do
        Bulletin.config.occurrence_cap = 2
        3.times { @store.record(payload) }

        issue = Issue.sole
        assert_equal 3, issue.occurrence_count, "aggregate count keeps climbing"
        assert_equal 2, issue.occurrences.count, "but the evidence ring is capped"
      end

      test "an empty warning list is a no-op" do
        @store.record(payload(warnings: []))
        assert_equal 0, Issue.count
      end

      test "prune! removes issues past the retention window" do
        @store.record(payload)
        Issue.sole.update_column(:last_seen_at, Time.now - (8 * 24 * 60 * 60))

        @store.prune!

        assert_equal 0, Issue.count
        assert_equal 0, Occurrence.count
      end

      test "prune! keeps issues inside the retention window" do
        @store.record(payload)
        @store.prune!
        assert_equal 1, Issue.count
      end
    end
  end
end
