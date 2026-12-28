# frozen_string_literal: true

SCREENSHOT_DIR = 'screenshots'

# Runs once before the first scenario (replaces AfterConfiguration, removed in Cucumber 8).
BeforeAll do
  FileUtils.rm_rf(SCREENSHOT_DIR)
  FileUtils.mkdir_p(SCREENSHOT_DIR)
end

# A fresh session per scenario: UiAutomator2 clears app data on start (noReset defaults to false),
# so favourites and history from one scenario never leak into the next (test isolation).
Before('not @apidemos') do
  $driver.start_driver
  dismiss_system_dialogs
end

# features/learning/07 runs on Appium's ApiDemos app instead of the converter.
Before('@apidemos') do
  $driver = APIDEMOS_DRIVER
  $driver.start_driver
  dismiss_system_dialogs(ready: { accessibility_id: 'Views' })
end

After do |scenario|
  if scenario.failed?
    begin
      file = File.join(SCREENSHOT_DIR, "#{Time.now.strftime('%Y-%m-%d_%H.%M.%S')}.png")
      $driver.screenshot(file)
      attach(file, 'image/png') # `embed` was removed in Cucumber 4; `attach` puts it in the HTML report
      # The screen's element tree (XML) shows which ids and texts were really there.
      source = $driver.get_source
      attach(source, 'text/xml')
      # CI logs are often easier to reach than downloaded reports: print a short summary there.
      log(AppiumAndroid::PageSummary.lines(source).join("\n")) if ENV['CI']
    rescue StandardError => e
      log("Could not take a failure screenshot: #{e.message}")
    end
  end
ensure
  $driver.driver_quit
  $driver = CONVERTER_DRIVER # back to the converter after an @apidemos scenario
end
