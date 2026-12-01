# Lumen: fasting tracker for iPhone

An original SwiftUI fasting app. Everything is free and on-device: no account, ads or paywall.

## Run it
1. On a Mac with **Xcode 16 or newer**, install XcodeGen (`brew install xcodegen`) and run `xcodegen` in this folder. It creates `Lumen.xcodeproj` from `project.yml`. (Every CI run also uploads a generated project as a download.)
2. In `project.yml`, change `BASE_BUNDLE_ID` from `com.example.lumen` to something unique (e.g. `org.yourname.lumen`) and run `xcodegen` again. The widget's bundle ID and the shared App Group follow from it.
3. Open `Lumen.xcodeproj`. For both the **Lumen** and **LumenWidgets** targets, open Signing & Capabilities and pick your Apple ID team.
4. Choose an iPhone simulator, or plug in your iPhone, and press **Run** (⌘R). Requires iOS 17+.

## Build checks
GitHub Actions (`.github/workflows/build.yml`) generates the project, builds the app and widgets, and runs the unit tests on a macOS runner for every push.

## What's in it
- **Plans**: 12:12, 14:10, 16:8, 18:6, 20:4, OMAD (23:1), 5:2, 4:3 alternate-day, 24h weekly, 36h, 48h, 72h.
- **Custom plans**: any daily split (in half hours), weekly patterns (fast days per week + calorie cap), or long fasts up to 7 days.
- **Live ring**: colour bands match body stages, with markers that light up as each stage is reached, plus a second lap past your goal.
- **Body stages** (9): Digesting, Settling, Glycogen burn, Fat burning, Ketosis, Autophagy, Deep ketosis, Growth hormone, Renewal. Each has what's happening, tips and an honest "how sure is the science" note.
- **Body tab**: vertical timeline showing "you are here".
- **Notifications** at each new stage, at goal, and 30 min before your eating window closes.
- **Eating window** countdown after a fast.
- **Fix mistakes**: edit start time, "I started earlier", change goal mid-fast, edit or log past fasts.
- **Journal**: mood + notes when ending a fast.
- **Progress**: streak, goals hit, average, longest, 7-day chart.
- **Safety**: onboarding check, warnings on fasts over 24h, refeed guidance.
- **Widgets**: Home Screen (small, medium) and Lock Screen (circle, rectangle, inline). They show the live timer, progress to goal, and the current body stage, which changes on time at each stage.
- **Live timer**: a Live Activity on the Lock Screen and in the Dynamic Island while a fast runs (can be turned off in Settings).
- **Siri and Shortcuts**: "Start a fast in Lumen", "End my fast in Lumen", "How long have I fasted in Lumen".
- **Import from the web version**: paste the backup from Lumen web (Settings > Import from Lumen web). Fasts are merged, never deleted.

## Code map
- `Lumen/Models` plans, stages (all body-stage text lives in `FastingStage.swift`), records
- `Lumen/Store/FastingStore.swift` state, persistence (JSON in Application Support), stats
- `Lumen/Services` notifications, Live Activity, Siri/Shortcuts intents, web backup import
- `Lumen/Shared` code shared with the widget extension (App Group state, Live Activity attributes)
- `Lumen/Views` screens
- `LumenWidgets` widget extension (widgets + Live Activity UI)
- `LumenTests` unit tests

## Ideas for next
Apple Health sync (fasting + weight), water and weight logging, Apple Watch app, TestFlight release.
