# frozen_string_literal: true

require 'cucumber/rake/task'
require 'rspec/core/rake_task'
require 'rubocop/rake_task'

desc 'Style and bug checks (RuboCop)'
RuboCop::RakeTask.new(:lint)

desc 'Unit tests for lib/ helpers, no device needed'
RSpec::Core::RakeTask.new(:spec)

desc 'Check every step in every feature has a step definition, no device needed'
Cucumber::Rake::Task.new(:dry_run) do |t|
  t.cucumber_opts = %w[--no-profile --dry-run --format progress --publish-quiet]
end

desc 'Run the scenarios on a device (needs an Appium server and an emulator or phone)'
Cucumber::Rake::Task.new(:features) do |t|
  t.profile = 'default'
end

desc 'Everything that runs without a device'
task default: %i[lint spec dry_run]
