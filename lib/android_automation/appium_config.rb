# frozen_string_literal: true

module AndroidAutomation
  # Builds the options hash that Appium::Driver.new expects.
  #
  # Why: the old env.rb hard-coded every capability. Reading them from environment variables
  # (with local defaults) lets the same code run on a laptop emulator, a real phone, CI or a
  # cloud device farm without editing code, and keeps secrets out of the repository.
  module AppiumConfig
    DEFAULT_SERVER_URL = 'http://127.0.0.1:4723' # Appium 2+ serves from "/", no more "/wd/hub"
    DEFAULT_APP = File.expand_path('../../features/support/PreciseUnitConversion.apk', __dir__)
    APP_PACKAGE = 'com.ba.universalconverter'
    APP_ACTIVITY = "#{APP_PACKAGE}.MainConverterActivity".freeze

    module_function

    # @param env [Hash] usually ENV; a plain Hash in unit tests
    def options(env = ENV)
      {
        caps: capabilities(env),
        appium_lib: {
          server_url: env.fetch('APPIUM_SERVER_URL', DEFAULT_SERVER_URL),
          # Implicit wait (seconds) used by find_element/text(...). Explicit waits are covered in the learning path.
          wait: Integer(env.fetch('IMPLICIT_WAIT', '10'))
        }
      }
    end

    # W3C capabilities: only standard keys (platformName) go unprefixed, everything
    # Appium-specific needs the "appium:" vendor prefix since Appium 2.
    def capabilities(env = ENV)
      caps = {
        platformName: 'Android',
        'appium:automationName': 'UiAutomator2',
        'appium:deviceName': env.fetch('DEVICE_NAME', 'Android Emulator'),
        'appium:app': env.fetch('APP_PATH', DEFAULT_APP),
        'appium:appPackage': APP_PACKAGE,
        'appium:appActivity': APP_ACTIVITY,
        # Accept Android runtime permission pop-ups up front so they never block a test.
        'appium:autoGrantPermissions': true,
        # Seconds the server waits for the next command before ending the session (was 3600).
        'appium:newCommandTimeout': Integer(env.fetch('NEW_COMMAND_TIMEOUT', '300'))
      }
      caps[:'appium:platformVersion'] = env['PLATFORM_VERSION'] if present?(env['PLATFORM_VERSION'])
      caps[:'appium:udid'] = env['UDID'] if present?(env['UDID'])
      caps
    end

    def present?(value)
      !value.nil? && !value.strip.empty?
    end
  end
end
