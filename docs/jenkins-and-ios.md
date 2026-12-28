# Jenkins and iOS

Two topics around the lessons: running this suite from Jenkins, and what changes when the app is an iPhone app.

## Run the suite from Jenkins

The [Jenkinsfile](../Jenkinsfile) does the same steps as the GitHub workflow: install, checks that need no phone, then the scenarios.

1. Prepare a machine with Ruby, Node.js, Java, the Android SDK and a phone or emulator ([setup](setup-and-troubleshooting.md)).
2. In Jenkins, add that machine as an agent (**Manage Jenkins > Nodes**) with the label `android`.
3. Create a **Pipeline** job, choose **Pipeline script from SCM**, and give it this repository.
4. Run it once. After that, **Build with Parameters** lets you pick the profile and the phone.

| Problem | Reason and fix |
|---|---|
| The job waits for ever: "There are no nodes with the label" | No agent has the label `android`, or it is offline |
| `adb: not found`, but it works in your terminal | Jenkins runs as another user. Set `ANDROID_HOME` and `PATH` on the agent (**Node properties > Environment variables**) |
| `adb devices` says `unauthorized` | Unlock the phone and accept the computer, as the user Jenkins runs as |
| Two builds disturb each other | One phone runs one session. `disableConcurrentBuilds()` queues the second build |

The Jenkinsfile was checked with Jenkins' own validator. It has not been run on an agent with a phone.

## What changes for iOS

Nothing in this section was run here: iOS automation needs a Mac with Xcode.

| Part | Android | iOS |
|---|---|---|
| Computer | Windows, Linux or macOS | macOS only |
| Driver | `npx appium driver install uiautomator2` | `npx appium driver install xcuitest` |
| `appium:automationName` | `UiAutomator2` | `XCUITest` |
| App file | `.apk` | `.app` for a simulator, a signed `.ipa` for a real phone |
| App identity | `appium:appPackage` and `appium:appActivity` | `appium:bundleId` |
| Fast native locator | `uiautomator` | `-ios predicate string`, `-ios class chain` |
| Locator that works on both | accessibility id | accessibility id |
| Back | Back button | No such button: tap the app's own back link |
| System pop-ups | `appium:autoGrantPermissions` | `appium:autoAcceptAlerts` |

The capabilities would look like this:

```ruby
{
  platformName: 'iOS',
  'appium:automationName': 'XCUITest',
  'appium:deviceName': 'iPhone 17',
  'appium:platformVersion': '26.0',
  'appium:app': '/path/to/MyApp.app',
  'appium:bundleId': 'com.example.myapp'
}
```

**What you can keep:** the feature files and most steps. **What you write again:** the screen objects, one set per platform behind the same method names. That is why steps should talk to screen objects and never to locators.

**Real iPhone:** Appium installs a helper app, WebDriverAgent, and Apple wants it signed. Most first-time problems are about that signing, so start with a simulator.
