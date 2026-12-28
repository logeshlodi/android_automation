# Learning roadmap

Work through the repo in this order. Each step names the files to read and a command to run.
Steps 1 to 3 need no phone; from step 4 on you need an emulator or a phone (see [setup-and-troubleshooting.md](setup-and-troubleshooting.md)).

| # | Topic | Read | Run |
|---|---|---|---|
| 1 | Installation and project setup | `Gemfile`, `package.json`, `.ruby-version` | `bundle install && npm ci` |
| 2 | How Cucumber finds steps | `features/*.feature`, `features/step_definitions/` | `bundle exec rake dry_run` |
| 3 | Unit testing framework code without a device | `lib/appium_android/`, `spec/` | `bundle exec rake spec` |
| 4 | Capabilities and the Appium session | `lib/appium_android/appium_config.rb`, `features/support/env.rb` | `npm run appium:doctor` |
| 5 | Hooks: start/stop session, screenshots, system pop-ups | `features/support/hooks.rb` | `bundle exec cucumber -p main` |
| 6 | Basic steps and assertions | `06_main_menu.feature`, `main_menu_steps.rb` | `bundle exec cucumber -p main` |
| 7 | Scenario Outline (data-driven) | `07_home_screen.feature` (`@conversions`) | `bundle exec cucumber --tags @conversions` |
| 8 | Lists and scrolling | `find_in_list` in `env.rb`, `scroll_to_text` in `base_screen.rb` | `bundle exec cucumber -p home` |
| 9 | Gestures with W3C Actions | `lib/appium_android/gestures.rb`, `08_gestures.feature` | `bundle exec cucumber -p gestures` |
| 10 | Forms and text input | `09_custom_conversions.feature` | `bundle exec cucumber -p custom` |
| 11 | Locator strategies | `features/learning/01_locator_strategies.feature`, `locator.rb` | `bundle exec cucumber --tags @locators` |
| 12 | Implicit and explicit waits | `features/learning/02_waits.feature`, `base_screen.rb#wait_until` | `bundle exec cucumber --tags @waits` |
| 13 | Screen Object Model, fluent interface | `lib/appium_android/screens/`, `03_screen_objects.feature` | `bundle exec cucumber --tags @screen_objects` |
| 14 | Data tables | `04_data_tables.feature` | `bundle exec cucumber --tags @data_tables` |
| 15 | Device actions: rotate, background, Back | `05_device_actions.feature` | `bundle exec cucumber --tags @device` |
| 15b | App lifecycle and diagnostics: terminate, activate, app state, device info, notifications, screenshot and page source, long press | `06_app_lifecycle_and_diagnostics.feature`, `Gestures.long_press` | `bundle exec cucumber --tags @lifecycle` |
| 16 | Tags and profiles | `cucumber.yml` | `bundle exec cucumber -p any` |
| 17 | Reports | `reports/report.html`, `reports/junit/` | open the HTML report |
| 18 | CI on an emulator | `.github/workflows/ci.yml`, `scripts/run-android-tests.sh` | push a branch |
| 18b | The same pipeline in Jenkins | `Jenkinsfile`, [jenkins-and-ios.md](jenkins-and-ios.md) | a Pipeline job on an agent labelled `android` |
| 19 | Real devices and device clouds | [framework-design.md](framework-design.md#running-elsewhere) | `UDID=<id> scripts/run-android-tests.sh` |
| 19b | What changes for iOS | [jenkins-and-ios.md](jenkins-and-ios.md#what-changes-for-ios) | |
| 20 | Interview preparation | [interview-prep.md](interview-prep.md) | |

## The three styles you will see

The repo keeps the original style next to the newer ones on purpose, so you can compare them:

1. **Inline steps** (`home_screen_steps.rb`): locators written straight in the step. Quick to start, hard to maintain once many steps use the same element.
2. **Helpers** (`find_in_list`, `AppiumAndroid::Gestures`): repeated code pulled into a method.
3. **Screen objects** (`lib/appium_android/screens/`, used by `learning_steps.rb`): one class per screen owns its locators and actions; steps only describe intent.
