# Find a topic

Every topic in this repository, and where it is.

## Start

| I want to... | Look at |
|---|---|
| install everything | [setup](setup-and-troubleshooting.md) |
| see how a step reaches the phone | [framework design](framework-design.md) |
| set capabilities | [appium_config.rb](../lib/appium_android/appium_config.rb) |
| list apps, find a package or activity name | [adb commands](setup-and-troubleshooting.md#useful-adb-commands) |

## Find and use elements

| I want to... | Look at |
|---|---|
| choose a locator | [learning 01](../features/learning/01_locator_strategies.feature) |
| wait the right way | [learning 02](../features/learning/02_waits.feature) |
| scroll to an item in a list | [base_screen.rb](../lib/appium_android/screens/base_screen.rb) |
| swipe, tap or long press | [gestures.rb](../lib/appium_android/gestures.rb), [feature 08](../features/08_gestures.feature) |
| type into a form | [feature 09](../features/09_custom_conversions.feature) |

## Control the phone and the app

| I want to... | Look at |
|---|---|
| rotate, send to background, press Back | [learning 05](../features/learning/05_device_actions.feature) |
| stop and start the app, read device info, open notifications | [learning 06](../features/learning/06_app_lifecycle_and_diagnostics.feature) |

## Build a framework

| I want to... | Look at |
|---|---|
| screen objects | [learning 03](../features/learning/03_screen_objects.feature), [screens](../lib/appium_android/screens) |
| data tables | [learning 04](../features/learning/04_data_tables.feature) |
| the same scenario with many values | [feature 07](../features/07_home_screen.feature) |
| hooks and failure screenshots | [hooks.rb](../features/support/hooks.rb) |
| tags and profiles | [cucumber.yml](../cucumber.yml) |
| test framework code without a phone | [spec](../spec) |

## Run it somewhere else

| I want to... | Look at |
|---|---|
| GitHub Actions with an emulator | [ci.yml](../.github/workflows/ci.yml) |
| Jenkins | [Jenkinsfile](../Jenkinsfile), [guide](jenkins-and-ios.md#run-the-suite-from-jenkins) |
| a real phone or a device cloud | [running elsewhere](framework-design.md#running-elsewhere) |
| iOS: what is different | [guide](jenkins-and-ios.md#what-changes-for-ios) |
| prepare for an interview | [interview prep](interview-prep.md) |
