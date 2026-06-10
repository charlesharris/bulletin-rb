# frozen_string_literal: true

Rails.application.routes.draw do
  mount Bulletin::Engine => "/bulletin"
end
