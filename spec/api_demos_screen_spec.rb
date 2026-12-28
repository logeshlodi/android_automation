# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe AppiumAndroid::Screens::ApiDemosScreen do
  describe '.scroll_to' do
    it 'builds a UiScrollable that scrolls until the row text shows' do
      expect(described_class.scroll_to('Drag and Drop')).to eq(
        'new UiScrollable(new UiSelector().scrollable(true)).setMaxSearchSwipes(20)' \
        '.scrollIntoView(new UiSelector().text("Drag and Drop"))'
      )
    end

    it 'escapes quotes so the Java expression stays valid' do
      expect(described_class.scroll_to('Say "hi"')).to end_with('.text("Say \\"hi\\""))')
    end

    it 'refuses an empty text' do
      expect { described_class.scroll_to(' ') }.to raise_error(ArgumentError)
    end
  end

  describe '.list_row' do
    it 'matches a menu row by its exact text without scrolling' do
      expect(described_class.list_row('Switches'))
        .to eq('new UiSelector().resourceId("android:id/text1").text("Switches")')
    end
  end

  describe '#gone?' do
    it 'is true once the row is no longer listed, and puts the implicit wait back' do
      driver = double('driver', no_wait: nil, default_wait: 5, set_implicit_wait: nil)
      allow(driver).to receive(:find_elements).and_return([:row], [])

      expect(described_class.new(driver).gone?('Views', timeout: 2)).to be(true)
      expect(driver).to have_received(:set_implicit_wait).with(5)
    end
  end

  describe '#by_id' do
    it 'adds the ApiDemos package to a short id' do
      driver = double('driver')
      allow(driver).to receive(:find_element).with(id: 'io.appium.android.apis:id/check1').and_return(:checkbox)

      expect(described_class.new(driver).by_id('check1')).to eq(:checkbox)
    end
  end

  describe '#open' do
    it 'scrolls to and taps each label in order' do
      driver = double('driver')
      rows = %w[Views Controls].to_h { |label| [label, double(label, click: nil, rect: [0, 0, 10, 10])] }
      allow(driver).to receive(:find_element) do |uiautomator:|
        rows.find { |label, _| uiautomator.include?("\"#{label}\"") }.last
      end
      screen = described_class.new(driver)
      allow(screen).to receive(:gone?).and_return(true)

      screen.open('Views', 'Controls')

      expect(rows.values).to all(have_received(:click))
    end

    it 'taps again when the first tap only stopped the list' do
      driver = double('driver')
      row = double('Switches', click: nil, rect: [0, 0, 10, 10])
      allow(driver).to receive(:find_element).and_return(row)
      screen = described_class.new(driver)
      allow(screen).to receive(:gone?).and_return(false, true)

      screen.open('Switches')

      expect(row).to have_received(:click).twice
    end
  end
end
