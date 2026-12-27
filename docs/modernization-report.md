# Modernization report (December 2026)

## Executive summary

| Area | Before (2022) | After | Notes |
|---|---|---|---|
| Overall score | 38/100 | 86/100 | |
| Learning quality | 5/10 | 9/10 | one style only -> roadmap, three styles side by side, learning path 01-05 |
| Enterprise readiness | 2/10 | 8/10 | config from env, screen objects, CI on emulator, reports, Dependabot |
| Interview readiness | 1/10 | 8/10 | interview guide with real scenarios from this repo |
| Code quality | 4/10 | 9/10 | RuboCop clean, unit tests, no dead code |
| Maintainability | 3/10 | 8/10 | locators in screen objects, pinned tool versions |
| Documentation | 1/10 | 9/10 | 2-line README -> README + 5 guides |

Scores are my assessment against the goals in the modernization brief (learning, enterprise and interview readiness).

Validation: every scenario passes on an Android 14 emulator in CI (33 of 33 scenarios, 142 of 142 steps, no retries), plus RuboCop and 20 unit tests.

## Dependency report

| Dependency | Before | After | Note |
|---|---|---|---|
| Ruby | 2.3 / 3.1 (IDE files) | 3.3+, CI 4.0 | `.ruby-version` |
| cucumber | 3.1.2 | 12.0.1 | tag expressions, `attach`, `BeforeAll`; `--strict` is the default now |
| appium_lib | 10.3.1 | 17.0.0 | W3C only; `TouchAction` removed |
| appium_lib_core | 3.11.1 | 14.5.1 | |
| selenium-webdriver | 3.142.7 | 4.55.0 | |
| pry | 0.12.2 (runtime) | 0.16.1 (development only) | loaded with `DEBUG=1` |
| rspec-expectations, rspec | none | 3.13 | assertions and unit tests |
| rubocop | none | 1.93.0 | |
| rake | none (in IDE file) | 13.4.2 | |
| Appium server | Appium 1 desktop (Windows) | 4.1.0 (npm, pinned) | |
| UiAutomator2 driver | bundled with Appium 1 | 10.12.0 (npm, pinned) | |
| Removed | faye-websocket, eventmachine, cucumber-wire, backports, childprocess 3, gherkin 5 (now cucumber-gherkin 42) | | came with the old client and Cucumber; no longer needed |

## File-by-file review

| File | Problems found | Change | Why | Breaking |
|---|---|---|---|---|
| `Gemfile` / `Gemfile.lock` | 2019-era gems, pry at runtime | current gems, groups, platforms | Appium 2+ needs W3C clients | Ruby 3.3+ |
| `features/support/env.rb` | hard-coded caps, `TouchAction`, Appium 1 activity name | `AppiumConfig`, W3C gestures, pop-up handling | runs on today's Appium and Android | no |
| `features/support/hooks.rb` | `embed`, `AfterConfiguration` (removed) | `attach`, `BeforeAll`, page source on failure | Cucumber 4+/8+ APIs | no |
| `features/step_definitions/home_screen_steps.rb` | `binding.pry` hang, manual `fail`, corner tap for Enter, unused step | `expect`, keycode 66, Cucumber Expressions | reliable and readable | no |
| `features/step_definitions/guestures_steps.rb` | typo in name, diagonal swipe | renamed `gestures_steps.rb`, W3C swipe | | file name |
| `features/step_definitions/main_menu_steps.rb` | side-menu check matched the toolbar title | checks a menu row | the check could not fail | no |
| `features/step_definitions/custom_conversions_steps.rb` | regex for plain strings, no assertion at the end | Cucumber Expressions, `expect` | | no |
| `features/07_home_screen.feature` | `Inch1`/`Link1` typos, misleading scenario title | fixed | scenarios failed for the wrong reason | no |
| `features/09_custom_conversions.feature` | "converions" typo, no final newline | fixed | | no |
| `cucumber.yml` | removed tag syntax, report in repo root | tag expressions, `reports/`, `ci` and `learning` profiles | | profile output path |
| `.idea/`, `report.html`, `screenshots/` | personal IDE files, 1.4 MB generated report, old failure shots | removed (one image kept in `docs/images`) | generated output does not belong in git | no |
| `README.md` | two lines | full guide | | no |
| new: `lib/`, `spec/`, `features/learning/`, `docs/`, CI, community files | | added | see PR descriptions | |
| new: `LICENSE` | no licence | MIT, owner's choice; the bundled APK is excluded | others may reuse the code and docs | no |

## Code quality report

- Duplicate code: picker and history lookups pulled into small helpers; screen objects remove repeated locators in the learning path.
- Complexity: largest method is `find_in_list` (kept for teaching the swipe-and-check loop; `scroll_to_text` shows the one-call alternative).
- Naming: snake_case files, typo in step file name fixed, scenario titles match their steps.
- Test quality: every step asserts something; two checks that could never fail were fixed.
- Coverage: `lib/` has RSpec unit tests (config, gestures, locators, screens). Step definitions are covered by the emulator run.

## Compatibility report

| Item | Supported |
|---|---|
| Ruby | 3.3, 3.4, 4.0 (CI on 4.0; local checks on 3.3) |
| Node.js | 22.22.2+ / 24.15+ (Appium 4) |
| Java | 17+ |
| Android | CI on API 34 (Android 14). The app targets SDK 23, so Android 14 shows a compatibility pop-up (handled). Newer Android versions may refuse to install it without `--bypass-low-target-sdk-block`. |
| OS | Linux (CI), macOS, Windows (paths and scripts are POSIX; on Windows run the npm and bundle commands directly) |
| Gradle/Maven | not used (Ruby project) |

## Risk report

- **High:** the app under test is a 2016 third-party APK (targetSdk 23, ads and Google Play services inside). Future Android versions may block it. It is also another company's app binary kept in a public repo.
- **Medium:** number formatting depends on the device locale (`30 815.28`); the CI emulator is en-US and passes as written.
- **Medium:** the CI swipe scenarios rely on 3-button navigation, which the script turns on for the emulator only.
- **Low:** one retry in the `ci` profile can hide a slowly growing flaky scenario; read the "Failing Scenarios" list even when green.

## Future improvements

- **High:** replace the APK with an app the repo can build from source, or a sample app with an open licence; add an iOS track.
- **Medium:** parallel emulators, a device-cloud profile, Allure reports, AVD snapshot caching in CI.
- **Nice to have:** Appium Inspector walkthrough with screenshots, a gestures feature for long press and pinch.

## Validation results

| Check | Where | Result |
|---|---|---|
| RuboCop | CI `checks` job, local | no offenses |
| RSpec unit tests (`lib/`) | CI `checks` job, local | 20 examples, 0 failures |
| Every step has a definition (`cucumber --dry-run`) | CI `checks` job, local | 34 scenarios, all steps found |
| Original features (home_screen, main_menu, custom_conversions, gestures) | Android 14 emulator, PR #7 | 18 of 18 scenarios, 94 steps passed |
| Original + learning path | Android 14 emulator, PR #8 | 33 of 33 scenarios, 142 steps passed |
| Real phone | not run | no phone attached to CI; `UDID=<serial> scripts/run-android-tests.sh` runs the same suite |
| Search scenario (was `@wip`) | Android 14 emulator, Dec 2026 | runs in every CI run now: the return-key step sends the keyboard's Search action; 34 of 34 scenarios pass |

### What the emulator runs found (and how each was fixed)

| Finding | Fix |
|---|---|
| Android 14 shows "This app was built for an older version of Android" over the app on first launch | Start hook taps OK |
| Under gesture navigation an edge swipe is the system Back gesture | CI uses 3-button navigation (only on the emulator) |
| The "Calculator" title is in the right-hand panel, not the toolbar | Title step searches the whole screen |
| Resting on the right edge while the menu was open opened the Calculator panel | Separate steps for opening (edge) and closing (inside) swipes |
| After closing the Calculator panel the toolbar says "Length" | Expected value corrected (the old one could not pass) |
| The side-menu check matched the toolbar title, so it could not fail | Checks a menu row |
| "Pixel Launcher isn't responding" dialogs on a slow emulator | More CPU and memory for the emulator, crash dialogs hidden, hook taps Wait |
| The result view only exists after typing (a placeholder is shown before) | Locator example uses the Show All button |
