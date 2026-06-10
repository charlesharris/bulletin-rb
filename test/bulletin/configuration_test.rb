# frozen_string_literal: true

require "test_helper"

module Bulletin
  class ConfigurationTest < ActiveSupport::TestCase
    test "ships dev-first defaults" do
      config = Configuration.new
      assert_equal :active_record, config.store
      assert_equal :active_job, config.write_strategy
      assert_equal 50, config.occurrence_cap
    end

    test "retention= coerces a Duration-like value to seconds" do
      config = Configuration.new
      config.retention = 1.hour
      assert_equal 3600, config.retention
    end

    test "retention= accepts raw seconds" do
      config = Configuration.new
      config.retention = 90
      assert_equal 90, config.retention
      assert_in_delta((Time.now - 90).to_f, config.retention_cutoff.to_f, 1.0)
    end

    test "store= rebuilds the memoized store" do
      Bulletin.config.store = :null
      assert_instance_of Store::Null, Bulletin.store

      Bulletin.config.store = :active_record
      assert_instance_of Store::ActiveRecord, Bulletin.store
    end

    test "enabled? honors an explicit boolean" do
      config = Configuration.new
      config.enabled = false
      refute config.enabled?
      config.enabled = true
      assert config.enabled?
    end

    test "enabled? evaluates a callable" do
      config = Configuration.new
      flag = false
      config.enabled = -> { flag }
      refute config.enabled?
      flag = true
      assert config.enabled?
    end
  end
end
