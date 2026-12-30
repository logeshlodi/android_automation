# Changelog

## Unreleased
- `Jenkinsfile` with a profile and device choice, `docs/jenkins-and-ios.md`, adb commands in the setup guide, and `docs/topic-finder.md`. Topics follow the Udemy course "Mobile Automation Appium Cucumber for Android&iOS + Jenkins"; the text and code are new.
- Learning path 06, `features/learning/06_app_lifecycle_and_diagnostics.feature` (`@learning @lifecycle`): terminate and activate the app with `app_state` checks, `mobile: deviceInfo`, the notification shade, a screenshot and page source saved as evidence, and a long press. New `Gestures.long_press` (W3C Actions) with unit tests. Topics follow the bookmarked amuthansakthivel/AppiumTraining and MobileAutomationFrameworkJava8; the code is new.
- Shared naming convention across the learning repos: `lib/android_automation(.rb)` -> `lib/appium_android(.rb)` and module `AndroidAutomation` -> `AppiumAndroid` (requires, specs, steps and support files updated)
- Top-level features numbered after the learning path: `06_main_menu.feature`, `07_home_screen.feature`, `08_gestures.feature`, `09_custom_conversions.feature`
- Docs file names are lowercase kebab-case (`docs/learning-roadmap.md`, `docs/framework-design.md`, ...); npm package name `learn-appium-android-ruby`
- Same scenarios, steps, tags and assertions; CI runs the same tests
- The search scenario (tagged `@wip`, never run) now runs in CI: "press return button on soft keyboard" sends the keyboard's Search action (`mobile: performEditorAction`) instead of KEYCODE_ENTER, which closed the search without opening the conversion

### Interview notes (December 29, 2026)

- Added "How to explain this repo in an interview" to `docs/interview-prep.md`: a two-minute answer, design choices with their trade-offs, one problem solved (STAR), follow-up questions and what to improve next. Linked from the README.

## 2.0.0 (2026-12)

### Phase 1: foundation
- Cucumber 3.1 -> 12.0, appium_lib 10 -> 17, selenium-webdriver 3 -> 4.55; Appium server 4.1.0 and UiAutomator2 10.12.0 pinned in npm
- W3C capabilities from environment variables; W3C Actions gestures replace TouchAction
- Fixed: leftover `binding.pry`, wrong right-to-left swipe, `Inch1`/`Link1` typos, removed Cucumber APIs (`embed`, `AfterConfiguration`, old tag syntax), weak side-menu check, toolbar-only title search
- Android 14 "built for an older version of Android" pop-up handled in a hook
- Failure screenshot and page source attached to the report
- Removed committed IDE files, HTML report and screenshots
- CI: lint, unit tests and step check, then the suite on an Android 14 emulator; Dependabot

### Phase 2: learning path
- Screen objects (`lib/android_automation/screens`), locator strategies, explicit waits, data tables, device actions
- RSpec unit tests with a fake driver

### Phase 3: documentation
- README, learning roadmap, framework design, setup and troubleshooting, interview prep, modernization report
- Contributing guide, security policy, issue and PR templates, CODEOWNERS
- MIT licence (the bundled third-party APK is excluded)

## 1.0.0 (2022-04)
- First version: Cucumber + Appium (Ruby) suite for the Unit Converter app
