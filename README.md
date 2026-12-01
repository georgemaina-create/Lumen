# Lumen: fasting tracker for iPhone

An original SwiftUI fasting app. Everything is free and on-device: no account, ads or paywall.

## Run it
1. On a Mac with **Xcode 16 or newer**, open `Lumen.xcodeproj`.
2. Select the **Lumen** target > Signing & Capabilities, pick your Apple ID team, and change the bundle ID from `com.example.lumen` to something unique (e.g. `org.yourname.lumen`).
3. Choose an iPhone simulator, or plug in your iPhone, and press **Run** (⌘R). Requires iOS 17+.

If the project won't open in an older Xcode, install XcodeGen (`brew install xcodegen`) and run `xcodegen` in this folder.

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

## Code map
- `Lumen/Models` plans, stages (all body-stage text lives in `FastingStage.swift`), records
- `Lumen/Store/FastingStore.swift` state, persistence (JSON in Application Support), stats
- `Lumen/Services/NotificationManager.swift` local notifications
- `Lumen/Views` screens

## Ideas for v2
Home Screen widget and Lock Screen Live Activity, Apple Health sync (fasting + weight), water and weight logging, Apple Watch app.
