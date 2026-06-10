# frozen_string_literal: true

require "test_helper"

module Bulletin
  class WarningTest < ActiveSupport::TestCase
    # Mimics a Bullet::Notification::NPlusOneQuery closely enough for extraction:
    # the call stack lives in @callers and the class name drives the kind.
    class FakeNotification
      def self.name = "Bullet::Notification::NPlusOneQuery"

      def initialize
        @callers = ["app/models/invoice.rb:10", "app/controllers/invoices_controller.rb:5"]
      end

      def base_class = "Invoice"
      def associations = [:line_items, :supplier]
      def title = "USE eager loading detected"
      def body = "Invoice => [:line_items]\nAdd to your query: .includes([:line_items])"
    end

    setup { @data = Warning.from(FakeNotification.new) }

    test "underscores the notification class into a kind" do
      assert_equal "n_plus_one_query", @data["kind"]
    end

    test "stringifies base_class and associations" do
      assert_equal "Invoice", @data["base_class"]
      assert_equal %w[line_items supplier], @data["associations"]
    end

    test "joins title and body into advice" do
      assert_includes @data["advice"], "USE eager loading detected"
      assert_includes @data["advice"], ".includes([:line_items])"
    end

    test "extracts the call stack from @callers" do
      assert_equal 2, @data["backtrace"].size
      assert_includes @data["backtrace"].first, "invoice.rb:10"
    end

    test "produces a fully JSON-safe hash" do
      assert_equal @data, JSON.parse(JSON.generate(@data))
    end

    test "tolerates notifications missing title/body" do
      bare = Class.new(FakeNotification) do
        def title = (raise "no title")
        def body = nil
      end.new
      data = Warning.from(bare)
      assert_kind_of String, data["advice"]
    end
  end
end
