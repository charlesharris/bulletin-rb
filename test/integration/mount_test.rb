# frozen_string_literal: true

require "test_helper"

module Bulletin
  class MountTest < ActionDispatch::IntegrationTest
    test "the engine mounts and renders the issues index" do
      Bulletin.config.authenticate_with = ->(_request) { true }

      get "/bulletin/"

      assert_response :success
      assert_match "a memory for Bullet", response.body
    end

    test "a recorded issue appears in the mounted UI" do
      Bulletin.config.authenticate_with = ->(_request) { true }
      Store::ActiveRecord.new.record(payload)

      get "/bulletin/"

      assert_response :success
      assert_match "Invoice", response.body
    end

    test "access fails closed when no authenticator is configured" do
      Bulletin.config.authenticate_with = nil

      get "/bulletin/"

      assert_response :forbidden
    end

    test "Bulletin::Middleware is inserted directly after Bullet::Rack" do
      names = Rails.application.middleware.map(&:name)

      assert_includes names, "Bulletin::Middleware"
      assert_equal names.index("Bullet::Rack") + 1,
                   names.index("Bulletin::Middleware"),
                   "Bulletin must run inside Bullet::Rack to read its collector"
    end
  end
end
