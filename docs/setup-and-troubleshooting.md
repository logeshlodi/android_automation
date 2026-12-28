# Setup and troubleshooting

## Prerequisites

| Tool | Version | Check |
|---|---|---|
| Ruby | 3.3 or newer (CI: `.ruby-version`, 4.0) | `ruby -v` |
| Bundler | 4.x | `bundle -v` |
| Node.js | 22.22.2+ (Appium 4 requirement) | `node -v` |
| Java JDK | 17+ (UiAutomator2 signs and installs its server) | `java -version` |
| Android SDK | platform-tools, an emulator image (API 34 used in CI) | `adb version` |

Set `ANDROID_HOME` (or `ANDROID_SDK_ROOT`) to the SDK folder and put `$ANDROID_HOME/platform-tools` on `PATH`.

## Step by step

```bash
git clone https://github.com/logeshlodi/learn-appium-android-ruby.git
cd learn-appium-android-ruby
bundle install
npm ci                              # Appium 4.1.0 + UiAutomator2 10.12.0 into node_modules
npm run appium:doctor               # checks Java, Android SDK, adb
bundle exec rake                    # lint + unit tests + step check (no device)
emulator -avd <your_avd> &          # or plug in a phone
scripts/run-android-tests.sh        # starts Appium, runs the default profile, writes reports/
```

Run one feature, one scenario or one tag (Appium must be running: `npm run appium` in another terminal):

```bash
bundle exec cucumber features/07_home_screen.feature
bundle exec cucumber features/07_home_screen.feature:8
bundle exec cucumber --tags "@home_screen and not @wip"
bundle exec cucumber -p gestures
```

Reports: `reports/report.html` (open in a browser; failure screenshots and the screen's XML are attached), `reports/junit/` for CI tools, `reports/appium.log` from the script.

## IDE

- **RubyMine / IntelliJ with the Ruby plugin:** open the folder, set the Ruby SDK to your installed Ruby, right-click a feature or scenario to run it (the Cucumber plugin picks up `cucumber.yml`).
- **VS Code:** install the Ruby LSP and Cucumber (Gherkin) extensions; run from the terminal.

## Useful adb commands

| I want to... | Command |
|---|---|
| see the connected phones | `adb devices` |
| list the installed apps | `adb shell pm list packages` |
| see which app and activity is open now (for `appPackage` and `appActivity`) | `adb shell dumpsys activity activities` and look for `ResumedActivity` |
| find where an app's APK is, then copy it | `adb shell pm path <package>`, then `adb pull <that path>` |
| clear an app's data | `adb shell pm clear <package>` |
| read the phone's log | `adb logcat` |

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `Neither ANDROID_HOME nor ANDROID_SDK_ROOT environment variable was exported` | Set `ANDROID_HOME` to the SDK folder and restart the terminal. |
| `Could not find a connected Android device` | Start the emulator or connect the phone; `adb devices` must list it. |
| First step fails with NoSuchElementError, screenshot shows "This app was built for an older version of Android" | The hook taps OK automatically; if it still fails, the dialog text or button id changed on your Android version. Check `reports/report.html` for the page source. |
| "<app> isn't responding" dialog covers the app | The emulator is short of CPU or memory. Give the AVD more cores and RAM; the start hook taps Wait, and CI sets `hide_error_dialogs`. |
| Edge swipes do nothing, or go Back | Gesture navigation treats edge swipes as Back. Switch to 3-button navigation: `adb shell cmd overlay enable com.android.internal.systemui.navbar.threebutton`. |
| `Failed to connect to 127.0.0.1:4723` | Appium is not running. Use `scripts/run-android-tests.sh` or `npm run appium`. |
| Install fails with `INSTALL_FAILED_DEPRECATED_SDK_VERSION` | Newer Android versions refuse apps with a very old targetSdk. Use an API 34 emulator, or install manually with `adb install --bypass-low-target-sdk-block`. |
| `binding.pry` does nothing | Run with `DEBUG=1`; pry is only loaded then. |
| Results show `30,815.28` instead of `30 815.28` | The app formats numbers by the device locale; use an English (US) emulator or change the expected values. |
| Very slow runs | Each scenario starts a new session. Check the emulator has hardware acceleration (KVM/HAXM/Hypervisor). |
