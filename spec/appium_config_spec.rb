# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe AndroidAutomation::AppiumConfig do
  describe '.capabilities' do
    it 'uses W3C capabilities with the appium: prefix and the bundled app by default' do
      caps = described_class.capabilities({})

      expect(caps).to include(platformName: 'Android', 'appium:automationName': 'UiAutomator2')
      expect(caps[:'appium:app']).to end_with('features/support/PreciseUnitConversion.apk')
      expect(File).to exist(caps[:'appium:app'])
      expect(caps.keys - [:platformName]).to all(start_with('appium:'))
    end

    it 'reads device settings from the environment' do
      caps = described_class.capabilities('DEVICE_NAME' => 'Pixel 8', 'PLATFORM_VERSION' => '14',
                                          'UDID' => 'emulator-5554', 'APP_PATH' => '/tmp/app.apk')

      expect(caps).to include('appium:deviceName': 'Pixel 8', 'appium:platformVersion': '14',
                              'appium:udid': 'emulator-5554', 'appium:app': '/tmp/app.apk')
    end

    it 'leaves out optional capabilities that are blank' do
      caps = described_class.capabilities('PLATFORM_VERSION' => ' ', 'UDID' => '')

      expect(caps).not_to include(:'appium:platformVersion', :'appium:udid')
    end
  end

  describe '.options' do
    it 'points at a local Appium 2+ server with a 10 second implicit wait by default' do
      expect(described_class.options({})[:appium_lib]).to eq(server_url: 'http://127.0.0.1:4723', wait: 10)
    end

    it 'rejects a wait that is not a number' do
      expect { described_class.options('IMPLICIT_WAIT' => 'ten') }.to raise_error(ArgumentError)
    end
  end
end
