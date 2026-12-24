# frozen_string_literal: true

source 'https://rubygems.org'

# Ruby 3.3 is the oldest Ruby still getting security fixes; CI runs on the version in .ruby-version.
ruby '>= 3.3'

# BDD runner: features/*.feature are executed by Cucumber, step code lives in features/step_definitions.
gem 'cucumber', '~> 12.0'
# Ruby client for the Appium server (wraps appium_lib_core + selenium-webdriver 4, W3C protocol only).
gem 'appium_lib', '~> 17.0'
# expect(...).to eq(...) style assertions with readable failure messages.
gem 'rake', '~> 13.4'
gem 'rspec-expectations', '~> 3.13'

group :development, :test do
  # Unit tests for the helpers in features/support (run without a phone or emulator).
  gem 'rspec', '~> 3.13'
  # Style and bug checks for Ruby code.
  gem 'rubocop', '~> 1.93', require: false
end

group :development do
  # Interactive debugger. Run with DEBUG=1 and put `binding.pry` where you want to stop (never commit it).
  gem 'pry', '~> 0.16'
end
