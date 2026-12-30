# Interview preparation: Appium, mobile automation and Cucumber (Ruby)

Questions are grouped by topic and level. Short answers here; follow the links in "References" to go deeper.

## How to explain this repo in an interview

**Two-minute answer**

"This is my Appium practice repo for Android, written in Ruby with Cucumber. I started it in 2022 and modernized it in December 2026. It is a learning repo, not an app I test at work. The app under test is a third-party Unit Converter APK bundled in `features/support/`. The stack is Ruby 3.3 or later (CI uses 4.0), Cucumber 12, appium_lib 17 on selenium-webdriver 4.55, and the Appium 4.1.0 server with the UiAutomator2 10.12.0 driver, both pinned in `package.json`. Feature files sit in `features/`, with a numbered learning path in `features/learning/`. Framework code sits in `lib/appium_android/`: `AppiumConfig`, `Gestures`, `Locator` and screen objects. `spec/` holds RSpec unit tests that need no device. `bundle exec rake` runs RuboCop, RSpec and a Cucumber dry run that checks every step has a definition. On GitHub Actions a second job starts an Android 14 emulator, installs Appium from the lock file and runs every scenario. It shows that I can make mobile tests reproducible in CI, not only on my own phone."

**Design choices and why**

- **Settings from environment variables** (`AppiumConfig`): one code base for a laptop, CI, a real phone (`UDID`) or another build (`APP_PATH`), and no secrets in Git.
- **Screen objects that take the driver** (`lib/appium_android/screens/`): locators live in one place and screens can be unit tested with a fake driver. The older steps still use appium_lib's global `$driver`, kept so the original scenarios read the same.
- **W3C Actions for gestures** (`Gestures`): Appium 2 and later removed TouchAction, so swipes and the long press are built from W3C pointer actions and unit tested in `spec/gestures_spec.rb`.
- **Pinned server and driver** (`package.json`, `package-lock.json`): CI installs the exact Appium and UiAutomator2 versions, so a new release cannot change a run without a pull request.
- **One retry only in the `ci` profile** (`cucumber.yml`): emulators are noisier than phones. The trade-off is that a retry can hide a growing flake, so the flaky list is read even when green.

**One problem I solved**

- **Situation:** the search scenario was tagged `@wip` and never ran. Pressing Enter closed the search instead of opening the conversion.
- **Task:** make the scenario run in every CI build without changing what it checks.
- **Action:** the "press return button on soft keyboard" step now sends the keyboard's Search action with `mobile: performEditorAction` instead of `KEYCODE_ENTER`.
- **Result:** the modernization report records 34 of 34 scenarios passing on the Android 14 emulator, with the search scenario included.

**Follow-up questions to expect**

- *How do you handle a system pop-up you did not expect?* A start hook taps OK on Android 14's "built for an older version of Android" dialog (`features/support/hooks.rb`, with the helper in `env.rb`).
- *How do you know every step has code behind it?* `cucumber --dry-run` runs in `bundle exec rake` and in the CI checks job.
- *Why did swipes fail on the emulator at first?* Under gesture navigation an edge swipe is the system Back gesture, so CI turns on 3-button navigation for the emulator only.
- *What do you get when a scenario fails?* A screenshot and the page source attached to the report (`hooks.rb`).
- *How would you run on a real phone?* `UDID=<serial> scripts/run-android-tests.sh` runs the same suite.

**If they ask what you would improve**

- Replace the third-party APK with an app built from source or one with an open licence, and add an iOS track.
- Parallel emulators and a device-cloud profile.
- Allure reports and AVD snapshot caching in CI.

## 1. Appium basics

**Beginner**
- *What is Appium?* An open-source server that automates native, hybrid and mobile web apps over the W3C WebDriver protocol. Clients in any language send HTTP commands; platform drivers (UiAutomator2, Espresso, XCUITest) do the work on the device.
- *What changed in Appium 2 and later?* Drivers and plugins are installed separately (`appium driver install uiautomator2`), the base path is `/` (no `/wd/hub`), only W3C capabilities are accepted (vendor ones need the `appium:` prefix), and old JSONWP commands such as TouchAction are gone.
- *What are desired capabilities?* Key/value settings for the session: platform, device, app, automation name, timeouts. See `AppiumConfig`.

**Intermediate**
- *UiAutomator2 vs Espresso driver?* UiAutomator2 is black-box and can touch any app or system UI (needed for the "older Android" pop-up here). Espresso runs inside the app, is faster and syncs with the UI thread, but needs the app's debug build and cannot touch other apps.
- *How do you find locators?* Appium Inspector, `adb shell uiautomator dump`, or `driver.page_source`. This repo attaches the page source to the report on failure.
- *Why is XPath discouraged on mobile?* The whole UI tree must be serialised to XML on each search, which is slow, and absolute paths break with small layout changes.

**Advanced**
- *How would you run 200 scenarios in under 15 minutes?* Parallel emulators or a device cloud, one Appium session per worker with unique `udid`, `systemPort` and `mjpegServerPort`, shard by feature, reuse sessions and reset state instead of reinstalling, cache AVD snapshots.
- *How do you handle a system dialog you cannot predict?* A hook that checks for known dialogs and taps them (see `dismiss_old_android_warning`), `autoGrantPermissions`, or `mobile: acceptAlert` on iOS.

**Common mistakes:** sleeping instead of waiting; mixing long implicit waits with explicit waits; absolute XPath; one giant scenario; leaving `binding.pry` in code (this repo had one).

## 2. Locators and waits

- *Order of preference?* accessibility id, resource id, UiAutomator/predicate (platform-specific but fast), XPath last.
- *Implicit vs explicit wait?* Implicit: every find retries up to N seconds. Explicit: wait for a specific condition with its own timeout and message. Mixing them makes timeouts add up unpredictably; this repo uses a short implicit wait for lookups and explicit waits for conditions.
- *How do you wait for something to disappear?* Set the implicit wait to 0 (`no_wait`) and poll `find_elements(...).empty?` with an explicit wait.

## 3. Gestures

- *How do you swipe in modern Appium?* W3C Actions: a `touch` pointer moves, presses, pauses, moves and lifts (`Gestures.swipe`). Driver shortcuts like `mobile: swipeGesture` and `mobile: scrollGesture` are faster but Android-only.
- *Why use screen fractions?* Pixel coordinates break on other screen sizes.
- *How do you scroll to an item in a long list?* Android: `UiScrollable(...).scrollIntoView(...)` via the `uiautomator` locator (one call). Portable: swipe and re-check until found or the screen stops changing (`find_in_list`).

- *How do you long press?* The same W3C pointer: move, press, pause about a second, lift (`Gestures.long_press`). Android sees 0.5 s or more as a long press.
- *How do you reset the app between tests without reinstalling?* `terminate_app` then `activate_app`, and `app_state` to check; or a new session with `noReset: false`, which clears app data (this repo's `Before` hook).
- *How do you find out which device a test got?* `mobile: deviceInfo` (UiAutomator2): API level, model, manufacturer, in one call. Log it, so a failure on one model is easy to spot.
- *What evidence do you keep from a failure?* A screenshot and the page source (the element tree as XML), attached to the report; `06_app_lifecycle_and_diagnostics.feature` saves both on purpose.

## 4. Cucumber and BDD

- *Scenario Outline vs data table?* Outline repeats the scenario per row (new session each time, separate results). Data table passes rows to one step (one session, one result).
- *Cucumber Expressions vs regular expressions?* `{string}`, `{int}` are easier to read; keep regex for alternatives such as `(enabled|disabled)`.
- *How do tags work?* `--tags "@a and not @wip"`. Profiles in `cucumber.yml` save common combinations.
- *Background vs Before hook?* Background is visible business context in the feature file; Before hooks are technical setup hidden from readers.
- *How do you keep step definitions maintainable?* Small generic steps, screen objects underneath, no logic in feature files, no step calling another step.

## 5. Framework design and CI

- *Why put helpers in `lib/` instead of `features/support`?* They can be unit tested with RSpec and reused outside Cucumber.
- *How does this repo run on CI?* GitHub Actions starts an Android 14 emulator with KVM, installs Appium from `package-lock.json`, runs `scripts/run-android-tests.sh ci`, and uploads HTML/JUnit reports.
- *How do you handle flaky tests?* Find the cause first (timing, data, environment). Use one retry in CI only to keep the pipeline moving, and track which scenarios needed it.

## Real enterprise scenarios

1. **New Android version breaks the suite on day one.** Here: Android 14 added a warning dialog for old apps. Fix with a hook, and raise the app's targetSdk with the developers.
2. **Locators change every release.** Agree on accessibility ids with developers, add a lint rule in the app, keep locators in screen objects.
3. **Tests pass locally, fail in CI.** Compare locale (number formats), screen size, animations, network; collect page source and screenshots on failure.
4. **Edge swipes work on one phone and not another.** Gesture navigation turns edge swipes into Back. Here CI switches the emulator to 3-button navigation, and the steps separate "swipe in from the edge" (open a panel) from swipes that start inside (close it).
5. **Random "isn't responding" dialogs in CI.** The emulator lacks CPU or memory. Give it more, hide crash dialogs on test devices, and handle known dialogs in a hook.
6. **Suite too slow.** Parallelise, reuse sessions, move logic checks down to unit/API tests and keep only key journeys in UI tests.

## FAQ

- *Do I need Android Studio?* No, only the SDK command-line tools, an emulator image and Java.
- *Can the same tests run on iOS?* The Gherkin can; locators and some actions differ. Screen objects per platform keep steps shared.

## References

- Appium docs: https://appium.io/docs/en/latest/
- UiAutomator2 driver: https://github.com/appium/appium-uiautomator2-driver
- appium_lib (Ruby): https://github.com/appium/ruby_lib
- Cucumber Ruby: https://cucumber.io/docs/installation/ruby/
- W3C WebDriver Actions: https://www.w3.org/TR/webdriver/#actions
