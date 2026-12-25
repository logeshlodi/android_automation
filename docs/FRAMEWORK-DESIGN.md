# Framework design

## Architecture

```
features/*.feature            Gherkin scenarios (what the app should do), grouped by tag
features/learning/*.feature   learning path, one topic per file
features/step_definitions/    Ruby code for each Gherkin step
features/support/env.rb       loads libraries, creates $driver, shared helpers
features/support/hooks.rb     session per scenario, pop-up handling, failure screenshot + page source
lib/android_automation/       plain Ruby, no Cucumber: config, gestures, locators, screen objects
spec/                         RSpec unit tests for lib/ (no phone needed)
cucumber.yml                  profiles: tag selections and report formats
scripts/run-android-tests.sh  start Appium, wait for it, run a profile
package.json                  Appium server + UiAutomator2 driver versions
```

Request path: Cucumber step -> appium_lib (`$driver`) -> appium_lib_core / selenium-webdriver -> HTTP (W3C WebDriver) -> Appium server -> UiAutomator2 driver -> UiAutomator2 server app on the device -> Android UiAutomator -> the app.

## Patterns used, and why

| Pattern | Where | Why here | When not to |
|---|---|---|---|
| Configuration from environment | `AppiumConfig` | One code base for laptop, CI, real phone, device cloud; no secrets in git | A handful of fixed local values may not need it |
| Screen Object Model | `screens/` | Locators in one place; steps read like the feature | Tiny suites: inline steps are fine |
| Fluent interface | `HomeScreen#enter`, `#switch_units` | Chains read like a user's actions | When a method's return value is a real result |
| Dependency injection | screens take the driver in `initialize` | Screens can be unit tested with a fake driver | |
| Strategy (lookup table) | `Locator::STRATEGIES` | Data-driven locator examples, clear error for typos | |
| Global driver (`$driver`, `promote_appium_methods`) | `env.rb`, older steps | appium_lib's documented quick start; keeps the original steps unchanged | Larger suites: pass the driver explicitly (screen objects) |
| Retry | `ci` profile `--retry 1` | Emulators are noisier than phones | Never to hide real bugs: read the flaky list |

## Enterprise perspective

**Why companies use Appium + Cucumber:** one W3C protocol for Android and iOS, any client language, readable scenarios that business people can review, and the same CI flow as web tests.

**Disadvantages:** slower than Espresso/XCUITest written by app developers (an extra server hop), flakier on emulators, Gherkin adds a layer to maintain.

**Scalability:** run scenarios in parallel on several emulators or a device cloud (each process needs its own device: set `UDID` and a different `systemPort`), shard by tag, cache AVDs in CI.

**Maintainability:** prefer resource ids and accessibility ids that the app team commits to keeping; ask developers to add them. Keep locators in screen objects. Keep steps generic and reusable.

**Performance:** one session per scenario gives isolation but costs ~20 s each (install, start server). For large suites, reuse the session and reset app state with `terminate_app`/`activate_app` or `mobile: clearApp`.

**Security:** never commit device-cloud keys; pass them as CI secrets and environment variables. Keep `.env` out of git (already in `.gitignore`). Do not run tests against production accounts.

## Running elsewhere

- **Real phone:** enable USB debugging, `adb devices`, then `UDID=<serial> scripts/run-android-tests.sh`.
- **Another app build:** `APP_PATH=/path/to/app.apk`.
- **Remote Appium / device cloud:** set `APPIUM_SERVER_URL` to the provider's hub URL and add its vendor options (for example `bstack:options` or `sauce:options`) in `AppiumConfig.capabilities`. Keep the user name and key in CI secrets.
- **Parallel:** start one emulator per worker and give each worker its own `UDID` and Appium port; tools such as `parallel_tests` can split feature files between workers.
