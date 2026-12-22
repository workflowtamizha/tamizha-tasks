
# Tamizha Tasks

An original, free task-manager concept for iOS 17, built with SwiftUI.

Tamizha Tasks explores a familiar productivity category — planning work across **Today**, **Upcoming**, **Anytime**, and **Someday** — with its own name, design, and code. No third-party app name, design, assets, or code are copied.

**Free. No login. No payments. No account. No tracking.**

## Features

- Four lists: Today, Upcoming, Anytime, and Someday
- Add, edit, complete/reopen, and delete tasks (tap, swipe, or long-press)
- Priorities: Low, Medium, High — high-priority work sorts first
- Due dates with an optional date picker; overdue and due-today tasks surface in Today
- Projects and tags, with filter menus for both
- Search across titles, notes, projects, and tags
- Notes on every task
- Open/done counts per list with an original gradient header
- Local-only storage using `UserDefaults` (JSON-encoded tasks) — data never leaves the device
- Sample tasks on first launch so the app is explorable immediately

## Requirements

- iOS 17 or later
- Xcode 15 or later (to build locally)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate the Xcode project from `project.yml`

## Build locally

```bash
brew install xcodegen
xcodegen generate
open TamizhaTasks.xcodeproj
```

Then run the `TamizhaTasks` scheme on an iOS 17 simulator or device.

## Continuous integration

`.github/workflows/build.yml` runs on every push to `main` on a macOS runner. It installs XcodeGen, generates the project, builds an unsigned Release app for iPhoneOS, and uploads `TamizhaTasks-unsigned.zip` as a workflow artifact.

The unsigned build is for inspection and CI verification. Installing on a physical device requires signing with your own Apple ID / developer team in Xcode.

## Project structure

```text
.
├── project.yml                       # XcodeGen project definition (iOS 17)
├── TamizhaTasks/
│   ├── TamizhaTasksApp.swift         # App entry point
│   └── ContentView.swift             # Models, UserDefaults store, lists, editor
└── .github/workflows/build.yml       # macOS unsigned build + artifact
```

## Privacy

There is no sign-in, no payment flow, no analytics, and no network code. Tasks are stored only in `UserDefaults` on the device.

## Release

- **v1.0.0** — first public release: four lists, add/edit/complete/delete, tags, projects, search, priorities, due dates, and local storage.
