# android_automation

Automated testing of the Android "Unit Converter" app with Cucumber (BDD) and Appium, written in Ruby.

![Side menu of the app under test](docs/images/side-menu.png)

## Quick start

Needs Ruby 3.3+ (CI uses the version in `.ruby-version`), Node.js 22+, Java 17+, the Android SDK with an emulator or a phone with USB debugging.

```bash
bundle install          # Ruby gems: cucumber, appium_lib, rspec, rubocop
npm ci                  # Appium server + UiAutomator2 driver, versions pinned in package-lock.json
bundle exec rake        # no device needed: RuboCop, unit tests, check every step is defined
scripts/run-android-tests.sh          # starts Appium and runs the default profile on the connected device
bundle exec cucumber -p home          # or one profile from cucumber.yml (Appium must already be running: npm run appium)
```

Settings come from environment variables: `APPIUM_SERVER_URL`, `DEVICE_NAME`, `PLATFORM_VERSION`, `UDID`, `APP_PATH`, `IMPLICIT_WAIT`.
Reports are written to `reports/` (HTML and JUnit) and failure screenshots to `screenshots/`.

The full learning guide, interview preparation and modernization report follow in later pull requests.
