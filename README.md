# learn-appium-android-ruby

[![CI](https://github.com/logeshlodi/learn-appium-android-ruby/actions/workflows/ci.yml/badge.svg)](https://github.com/logeshlodi/learn-appium-android-ruby/actions/workflows/ci.yml)
![Ruby](https://img.shields.io/badge/Ruby-3.3%2B-red)
![Appium](https://img.shields.io/badge/Appium-4.1-purple)
![Cucumber](https://img.shields.io/badge/Cucumber-12-green)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A learning repository for **Android app automation with Appium, Cucumber (BDD) and Ruby**, from a first scenario to screen objects, gestures, device actions and CI on an emulator. Every scenario runs on an Android 14 emulator in GitHub Actions.

![Side menu of the app under test](docs/images/side-menu.png)

## Learning objectives

- Start an Appium session with W3C capabilities and understand the request path from a step to the phone
- Write Gherkin features, step definitions, hooks, tags and profiles
- Locate elements (id, accessibility id, XPath, UiAutomator, class name) and wait for them correctly
- Perform gestures with W3C Actions and device actions (rotate, background, Back)
- Move from inline steps to helpers to screen objects, and unit test framework code without a device
- Run the suite in CI on an emulator and read the reports

## Technology stack

| Tool | Version | Role |
|---|---|---|
| Ruby | 3.3+ (CI: 4.0) | language |
| Cucumber | 12.0 | BDD runner |
| appium_lib / appium_lib_core | 17.0 / 14.5 | Ruby Appium client |
| selenium-webdriver | 4.55 | W3C WebDriver layer |
| Appium server | 4.1.0 | automation server (npm) |
| UiAutomator2 driver | 10.12.0 | Android driver (npm) |
| RSpec, rspec-expectations | 3.13 | unit tests and assertions |
| RuboCop | 1.93 | lint |
| GitHub Actions + android-emulator-runner | v2 | CI on an Android 14 (API 34) emulator |

App under test: "Unit Converter" (`com.ba.universalconverter` 1.9), bundled at `features/support/PreciseUnitConversion.apk`.

## Folder structure

```
features/                 original features 06-09: main_menu, home_screen, gestures, custom_conversions
features/learning/        learning path 01-06: locators, waits, screen objects, data tables, device actions, app lifecycle
features/step_definitions/
features/support/         env.rb (driver, helpers), hooks.rb (session, pop-ups, screenshots), the APK
lib/appium_android/       AppiumConfig, Gestures, Locator, screens/ (screen objects)
spec/                     RSpec unit tests for lib/ (no device)
docs/                     roadmap, framework design, setup, interview prep, modernization report
scripts/run-android-tests.sh
cucumber.yml  Rakefile  Gemfile  package.json
```

## Quick start

Prerequisites: Ruby 3.3+, Node.js 22.22.2+, Java 17+, Android SDK with an emulator or a phone. Full guide: [docs/setup-and-troubleshooting.md](docs/setup-and-troubleshooting.md).

```bash
bundle install
npm ci                               # Appium + UiAutomator2, pinned
bundle exec rake                     # no device: RuboCop, unit tests, every step defined
scripts/run-android-tests.sh         # starts Appium, runs the default profile on the connected device
```

## Running tests

| What | Command |
|---|---|
| Everything ready (not `@wip`) | `scripts/run-android-tests.sh` or `bundle exec cucumber` |
| One profile | `bundle exec cucumber -p home` (`main`, `custom`, `gestures`, `learning`, `any`, `wip`, `ci`) |
| One feature / one scenario | `bundle exec cucumber features/07_home_screen.feature:8` |
| By tag | `bundle exec cucumber --tags "@conversions and not @wip"` |
| Unit tests only | `bundle exec rake spec` |
| Debug with pry | `DEBUG=1 bundle exec cucumber ...` and add `binding.pry` (never commit it) |

For `bundle exec cucumber`, start Appium first in another terminal: `npm run appium`.

## Reports

- `reports/report.html`: Cucumber HTML report; failed scenarios have a screenshot and the screen's XML attached
- `reports/junit/`: JUnit XML for CI dashboards
- `reports/appium.log`: Appium server log (when run through the script)
- CI uploads all of them as the `reports-api-34` artifact

## Configuration

| Variable | Default | Meaning |
|---|---|---|
| `APPIUM_SERVER_URL` | `http://127.0.0.1:4723` | Appium server or device-cloud hub |
| `DEVICE_NAME` | `Android Emulator` | device label |
| `PLATFORM_VERSION` | (any) | Android version to use |
| `UDID` | (any) | serial of a specific device (`adb devices`) |
| `APP_PATH` | bundled APK | another build of the app |
| `IMPLICIT_WAIT` | `10` | seconds each lookup retries |
| `NEW_COMMAND_TIMEOUT` | `300` | seconds the server keeps an idle session |

## Learning roadmap and interview preparation

- [docs/learning-roadmap.md](docs/learning-roadmap.md): 20 steps in order, with files and commands
- [docs/topic-finder.md](docs/topic-finder.md): every topic and where to find it
- [docs/jenkins-and-ios.md](docs/jenkins-and-ios.md): run the suite from Jenkins, and what changes for iOS
- [docs/framework-design.md](docs/framework-design.md): architecture, patterns, enterprise trade-offs, devices and clouds
- [docs/interview-prep.md](docs/interview-prep.md): beginner to advanced questions, real scenarios, common mistakes
- [How to explain this repo in an interview](docs/interview-prep.md#how-to-explain-this-repo-in-an-interview): a two-minute answer, design choices, one problem solved, follow-up questions
- [docs/modernization-report.md](docs/modernization-report.md): what changed in the 2026 update and why

## Best practices shown here

Stable ids and accessibility ids over XPath; explicit waits over `sleep`; one session per scenario for isolation; locators in screen objects; configuration from the environment; system pop-ups handled in hooks; unit tests for framework code; CI on a real Android runtime.

## Future enhancements

- iOS counterpart with XCUITest and shared Gherkin
- Parallel runs on several emulators (`parallel_tests`, unique `systemPort` per worker)
- Device-cloud profile (BrowserStack or Sauce Labs) driven by CI secrets
- Allure report
- Replace the bundled 2016 APK with an app built from source

## Contributing, security, licence

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md). Changes are listed in [CHANGELOG.md](CHANGELOG.md).

The code and docs are under the [MIT licence](LICENSE). The bundled app `features/support/PreciseUnitConversion.apk` belongs to its developer and is not covered by it.
