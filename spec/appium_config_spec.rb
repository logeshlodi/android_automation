# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe AppiumAndroid::AppiumConfig do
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

  describe '.apidemos_capabilities' do
    it 'starts ApiDemos with the same device settings' do
      caps = described_class.apidemos_capabilities('DEVICE_NAME' => 'Pixel 8')

      expect(caps).to include('appium:appPackage': 'io.appium.android.apis', 'appium:appActivity': '.ApiDemos',
                              'appium:deviceName': 'Pixel 8', 'appium:automationName': 'UiAutomator2')
      expect(caps[:'appium:app']).to end_with('features/support/apps/ApiDemos-debug.apk')
    end

    it 'reads another copy of the APK from APIDEMOS_APP_PATH' do
      expect(described_class.apidemos_capabilities('APIDEMOS_APP_PATH' => '/tmp/demos.apk')[:'appium:app'])
        .to eq('/tmp/demos.apk')
    end
  end

  describe '.options' do
    it 'picks the app with app:' do
      expect(described_class.options({}, app: :apidemos)[:caps][:'appium:appPackage']).to eq('io.appium.android.apis')
      expect(described_class.options({})[:caps][:'appium:appPackage']).to eq('com.ba.universalconverter')
    end

    it 'points at a local Appium 2+ server with a 10 second implicit wait by default' do
      expect(described_class.options({})[:appium_lib]).to eq(server_url: 'http://127.0.0.1:4723', wait: 10)
    end

    it 'rejects a wait that is not a number' do
      expect { described_class.options('IMPLICIT_WAIT' => 'ten') }.to raise_error(ArgumentError)
    end
  end
end
