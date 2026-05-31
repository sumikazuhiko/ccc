# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

`ccc` is a macOS application built with SwiftUI and Core Data (backed by CloudKit). It currently
contains the stock Xcode "App with Core Data + CloudKit" template: a master/detail list of `Item`
records keyed by a `timestamp`. The substantive feature code has not been written yet, so most work
here means replacing template scaffolding rather than extending an established architecture.

- **Platform:** macOS (`SDKROOT = macosx`, `MACOSX_DEPLOYMENT_TARGET = 26.2`)
- **Language:** Swift 5.0
- **Bundle identifier:** `aaaa.ccc`
- **Toolchain:** Xcode project (`ccc.xcodeproj`); no Swift Package Manager manifest, no third-party dependencies.

> Building and testing require macOS with Xcode. These tasks cannot run in a Linux container — make
> code edits there, but defer `xcodebuild` to a macOS environment.

## Build, run, and test

There are three targets — `ccc` (app), `cccTests` (unit), `cccUITests` (UI) — all driven by the
`ccc` scheme.

```sh
# Build the app
xcodebuild -project ccc.xcodeproj -scheme ccc -destination 'platform=macOS' build

# Run the full test suite (unit + UI)
xcodebuild -project ccc.xcodeproj -scheme ccc -destination 'platform=macOS' test

# Run a single unit test (Swift Testing) — filter by Target/Suite/case
xcodebuild test -project ccc.xcodeproj -scheme ccc -destination 'platform=macOS' \
  -only-testing:cccTests/cccTests/example

# Run a single UI test (XCTest)
xcodebuild test -project ccc.xcodeproj -scheme ccc -destination 'platform=macOS' \
  -only-testing:cccUITests/cccUITests/testExample
```

Day-to-day, open `ccc.xcodeproj` in Xcode and use Cmd-R (run) / Cmd-U (test).

## Architecture

The app follows the standard SwiftUI app lifecycle with Core Data injected through the environment:

- **`ccc/cccApp.swift`** — `@main` entry point. Owns the shared `PersistenceController` and injects its
  `viewContext` into the SwiftUI environment (`\.managedObjectContext`).
- **`ccc/Persistence.swift`** — `PersistenceController` wraps an `NSPersistentCloudKitContainer` named
  `ccc`, so the store syncs through CloudKit. Two entry points:
  - `PersistenceController.shared` — the live, on-disk store.
  - `PersistenceController.preview` — an in-memory store (`/dev/null`) seeded with sample `Item`s for
    SwiftUI previews and tests. Use this, not `shared`, for anything that should not touch real data.
- **`ccc/ContentView.swift`** — the only view. Reads `Item`s via `@FetchRequest` and mutates them
  (add/delete) directly against the injected `viewContext`, saving inline.
- **`ccc/ccc.xcdatamodeld/`** — the Core Data model. The single `Item` entity uses `codeGenerationType="class"`,
  meaning `Item` is generated at build time (there is no hand-written `Item.swift`). Add or change entities
  through this model rather than writing NSManagedObject subclasses by hand.

Because the container is CloudKit-backed, model changes must remain CloudKit-compatible (e.g. all
attributes optional or with defaults, no unique constraints).

### Testing conventions

- **Unit tests (`cccTests/`)** use the **Swift Testing** framework (`import Testing`, `@Test`, `#expect`),
  not XCTest. The target uses `@testable import ccc`.
- **UI tests (`cccUITests/`)** use **XCTest** (`XCUIApplication`).

## Known template debt

The template's error handling calls `fatalError(...)` in `addItem`, `deleteItems`, and the persistence
setup. These are placeholders flagged for replacement before shipping — prefer real error handling when
touching that code.
