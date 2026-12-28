# frozen_string_literal: true

module AppiumAndroid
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

    # Second app (features/learning/07): Appium's own ApiDemos, for the screens the converter does not
    # have (checkboxes, switches, spinners, alerts, drag and drop, a WebView). scripts/get-apidemos.sh
    # downloads it from the npm package android-apidemos (Apache-2.0) and checks its SHA-256.
    APIDEMOS_APP = File.expand_path('../../features/support/apps/ApiDemos-debug.apk', __dir__)
    APIDEMOS_PACKAGE = 'io.appium.android.apis'
    APIDEMOS_ACTIVITY = '.ApiDemos'

    module_function

    # @param env [Hash] usually ENV; a plain Hash in unit tests
    # @param app [Symbol] :converter (default) or :apidemos
    def options(env = ENV, app: :converter)
      {
        caps: app == :apidemos ? apidemos_capabilities(env) : capabilities(env),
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

    # The same session settings for ApiDemos. APIDEMOS_APP_PATH points at another copy of the APK.
    def apidemos_capabilities(env = ENV)
      capabilities(env).merge(
        'appium:app': env.fetch('APIDEMOS_APP_PATH', APIDEMOS_APP),
        'appium:appPackage': APIDEMOS_PACKAGE,
        'appium:appActivity': APIDEMOS_ACTIVITY,
        # Context switching (scenario "a WebView"): wait until the WebView has a page before listing it.
        'appium:ensureWebviewsHavePages': true
      )
    end

    def present?(value)
      !value.nil? && !value.strip.empty?
    end
  end
end
