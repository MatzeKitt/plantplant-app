# PlantPlant 🪴

A native iOS app for managing your house plants — watering & care reminders, rooms,
archive, and a full change log. Built with **SwiftUI + SwiftData**, targeting **iOS 26**,
with a **Liquid Glass** look and **dark mode** by default.

## Features

- **Plants** — add / edit / delete with name, scientific name, photo, room, acquired date,
  sunlight need, how dry the soil should get, notes, and per-care-type reminders.
- **Care types** — watering, fertilizing, misting, repotting and photo, each independently
  enabled with its own interval (1–730 days). Defaults 7 / 30 / 3 / 365 / 30 days.
- **Seasonal watering** — per-plant month sets that override the base watering interval, so a
  plant can drink weekly in summer and fortnightly in winter.
- **Overview** — sort by deadline or by name, search from the tab bar
  (diacritic-insensitive, over both names), and care-type chips on plants with something due.
- **Reminders tab** — a Reminders-app-style checklist grouped into Overdue / Today / Tomorrow /
  This Week / Later, each row tinted in its care-type colour; tap to mark done, swipe to snooze,
  or clear everything overdue and due today at once from the toolbar button.
- **Rooms** — define, rename, reorder, and delete rooms in Settings. A room with active plants
  refuses to delete.
- **Archive** — archive old plants (kept with history) and restore or delete them later.
- **Journal** — every completion, snooze, photo change, edit, archive and restore is logged,
  grouped by day, with edits recorded as readable diffs and photos attached.
- **Photo gallery** — a full-screen swipeable history of every photo a plant has had.
- **Local notifications** — reminders fire at the configured time (default **16:00**, set in
  Settings) on the due day, with same-day tasks merged into one notification. An optional
  **second reminder time** repeats the same day at another hour. A single-task reminder carries
  **Mark done** and a **Snooze…** action that takes a typed number of days.
- **Export** — Settings → Data writes the whole library to one `plantplant.export` JSON file
  (photos inline, downscaled to 2000 px), for handing to the web app.
- **Import** — Settings → Data reads one back: pick a file, see what's in it and what it would
  touch, then **Merge** (upsert by id, journal entries never duplicated, so re-importing the same
  file is a no-op) or **Replace everything**. Photos are checked against their content hash, and a
  failed import rolls back rather than leaving half a library.
- **Home screen widget** — "Needs Water" (small + medium), showing plants due today via a
  shared SwiftData store. **Currently disabled** — see the note in `project.yml`: App Groups
  and app extensions need a paid Apple Developer Program membership.

## Project layout

```
project.yml                      # XcodeGen project definition
PlantPlant/
  App/                           # App entry + root tab view
  Models/                        # SwiftData @Model types + shared container (shared w/ widget)
  Services/                      # CareService, NotificationManager, SampleData
    Export/                      # the plantplant.export format: DataExporter + DataImporter
  Views/                         # Plants, Reminders, Settings, Archive, Components
  Resources/                     # Assets.xcassets, Localizable.xcstrings, entitlements
PlantPlantTests/                 # Swift Testing suites: care logic + export
PlantPlantWidget/                # WidgetKit extension (Needs Water) — target disabled
```

## Getting started

### Prerequisites (one-time)

The machine had only the SDK installed, so before the first build you must accept the
license and install the iOS 26 simulator runtime:

```bash
sudo xcodebuild -license accept
sudo xcodebuild -runFirstLaunch
xcodebuild -downloadPlatform iOS      # installs the iOS 26 simulator runtime (multi-GB)
```

(`xcodegen` is already required to generate the project: `brew install xcodegen`.)

### Generate & run

**There is no `.xcodeproj` in the repository.** [project.yml](project.yml) is the source of truth
and the generated project is gitignored. Generate it first:

```bash
make generate      # xcodegen generate
open PlantPlant.xcodeproj
```

Re-run it whenever `project.yml` changes or a file is added. Pick an iOS 26 simulator and Run.
From the command line:

```bash
make build         # build for the iOS Simulator (iPhone 18 Pro)
make test          # run the test suites
make check         # everything CI would run
make clean         # remove build products and the generated project
```

### Signing

The Simulator build is **ad-hoc signed** and needs no Apple account. The settings live in
[Config/Signing.xcconfig](Config/Signing.xcconfig), not in `project.yml`.

To run on a device or archive for TestFlight, copy
[Config/Signing.local.xcconfig.example](Config/Signing.local.xcconfig.example) to
`Config/Signing.local.xcconfig` (gitignored), fill in your team and regenerate. iOS devices then
sign Automatically with that team. Don't set signing in Xcode's Signing pane instead: it writes
target-level settings, which outrank the file and are lost on `make generate`.

### Tests

The suites use **Swift Testing**, not XCTest, so `xcodebuild`'s own summary line reports
"Executed 0 tests" — read the `✔`/`✘` lines instead:

```bash
xcodebuild test -project PlantPlant.xcodeproj -scheme PlantPlant \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' 2>&1 | grep -E '✔|✘'
```

(Use whatever device `xcrun simctl list devices available` actually lists — the plain "iPhone 17"
is not installed on every machine.)

DEBUG launch arguments make the screens scriptable without driving taps:
`-seedSampleData`, `-seedSamplePhotos`, `-startTab reminders|plants|search|settings`,
`-showScreen ExportData|ImportData`, `-exportSampleData <path>`, `-dumpNotifications`.

## Crash reports

When PlantPlant crashes, it sends a report to the developer the next time it starts, so the crash can be fixed. To turn that off, turn off Settings → Send crash reports.

The reports go to `rustrak.kittmedia.com`, the developer's own server. It runs [Rustrak](https://rustrak.dev), an open source error tracker, so no third party receives them. The app creates them with the [Sentry SDK](https://github.com/getsentry/sentry-cocoa).

A report contains:

- where in the code the app crashed, and what its other threads were doing at that moment
- the error message, and the file paths of the app and the system libraries it uses
- the version of the app and when it was started
- the device model, the system version, the region setting and the memory

It contains no name, no account and no ID of you or your device. As with every connection, the server sees the IP address the report comes from. Nothing is sent unless the app crashes: no usage statistics, no network requests and no screenshots.

For development: [`CrashReporter.swift`](PlantPlant/App/CrashReporter.swift) is the same in all of the developer's apps, and [`CrashReporterDSN.swift`](PlantPlant/App/CrashReporterDSN.swift) names the Rustrak project the reports go to, one per app and platform. Debug builds report nothing, unless they get a DSN in the environment variable `CRASH_REPORTER_DSN`. Then `kill -SEGV <pid>` makes a report to try it with. Crashes aren't reported while a debugger is attached.

## Releasing

The app goes to TestFlight through Xcode Cloud. The generated Xcode project isn't committed, so
[ci_scripts/ci_post_clone.sh](ci_scripts/ci_post_clone.sh) runs right after Xcode Cloud clones the
repo. It installs XcodeGen, generates the project, resolves its packages and writes a `Config/Signing.local.xcconfig` with
Automatic signing for iOS. Xcode Cloud manages the certificates and profiles, and sets the build
number itself. For a new version, raise `MARKETING_VERSION` in [project.yml](project.yml).

The app's privacy manifest is [PrivacyInfo.xcprivacy](PlantPlant/Resources/PrivacyInfo.xcprivacy).
The crash reports are declared in the Sentry SDK's own manifest.
Update it when the code starts using another required-reason API.

To archive and upload by hand instead, use Product → Archive with "Any iOS Device" and then
Distribute App → TestFlight & App Store. Each upload of the same version needs a higher
`CURRENT_PROJECT_VERSION`.

## Configuration notes

- **Bundle IDs** are `com.kittmedia.plantplant` and `com.kittmedia.plantplant.widget`, with
  app group `group.com.kittmedia.plantplant`. Change them to your own (in `project.yml`, both
  `.entitlements` files, and `AppGroup.identifier` in `Models/SharedModelContainer.swift`),
  then re-run `xcodegen`. The App Group entitlement and the widget target are commented out in
  `project.yml` so the app builds under free personal-team signing; restore both with a paid
  account.
- **Swift language mode** is set to 5.0 in `project.yml` for a smooth first build; bump to
  6.0 if you want strict concurrency checking.
- **Notification budget.** iOS keeps at most 64 pending requests per app and silently drops the
  rest. `NotificationManager.pendingLimit` / `.reminderLimit` divide that between day reminders
  (soonest first) and the midnight badge rollovers; a second reminder time doubles the reminder
  side, so raise them together or not at all.
- **Dark mode** is forced via `.preferredColorScheme(.dark)` in `PlantPlantApp`. All colors
  live in the asset catalog with light + dark variants, so enabling light mode later is just
  removing that one modifier.
- The **app icon** ships light, dark and tinted 1024×1024 variants in
  `Assets.xcassets/AppIcon.appiconset`, generated from the two SVGs at the repo root.
