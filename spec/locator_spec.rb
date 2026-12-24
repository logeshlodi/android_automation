# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe AndroidAutomation::Locator do
  it 'maps the names used in feature files to find_element keys' do
    expect(described_class.build('accessibility id', 'Open navigation drawer'))
      .to eq(accessibility_id: 'Open navigation drawer')
    expect(described_class.build('UiAutomator', 'new UiSelector()')).to eq(uiautomator: 'new UiSelector()')
  end

  it 'explains which strategies exist when given an unknown one' do
    expect { described_class.build('css', '.x') }.to raise_error(ArgumentError, /use one of id, accessibility id/)
  end
end
