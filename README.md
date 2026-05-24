# MUNApp

A fully offline, native macOS application for managing Model United Nations
conferences — conferences, committees, delegates, sessions, motions, speakers
lists, roll-call votes, resolutions, and timers. All data lives in a local
SQLite database under `~/Library/Application Support/MUNApp/`.

The app is written in pure Swift + AppKit + the `sqlite3` C library, and is
built entirely from the command line. No Xcode IDE, no Storyboards, no
SwiftUI, no networking, no third-party Swift packages.

## Requirements

- macOS 11 or later
- Xcode Command Line Tools (`xcode-select --install`)
- Swift 5.5+ (ships with the Command Line Tools)
- The system `libsqlite3` (always present on macOS)

## Build & run

```bash
chmod +x build.sh bundle_app.sh clean.sh
./build.sh                 # release build, produces MUNApp.app
open MUNApp.app            # launch
```

The script does the equivalent of:

```bash
swift build -c release
./bundle_app.sh .build/release/MUNApp MUNApp.app
```

For a debug build:

```bash
./build.sh debug
```

To wipe build output:

```bash
./clean.sh
```

## What the build does

1. `swift build` compiles the `MUNApp` executable target with the system
   `CSQLite` module, linking against AppKit (transitively) and `libsqlite3`.
2. `bundle_app.sh` constructs a standard `.app` bundle:

```
MUNApp.app/
├── Contents/
│   ├── Info.plist
│   ├── MacOS/MUNApp
│   ├── Resources/
│   └── PkgInfo
```

3. `codesign --force --sign -` ad-hoc signs the bundle so Launch Services
   will accept it locally.

## Layout

```
Package.swift                  SwiftPM manifest
Info.plist                     macOS app metadata
build.sh / bundle_app.sh       CLI build + bundling
Sources/
├── CSQLite/                   System module exposing <sqlite3.h>
└── MUNApp/
    ├── main.swift             Entry point
    ├── AppCore/               AppDelegate, AppState, EventBus
    ├── Models/                Data models
    ├── Database/              SQLite wrapper + Schema migrations
    ├── Services/              CRUD services (one per entity)
    ├── Controllers/           NSViewController-based UI logic
    ├── UIComponents/          TimerView and AppKit helpers
    └── Utils/                 Logging + Date helpers
```

## Architecture

- **AppState** is the central singleton: owns the `Database` and all
  services, and tracks current sidebar selection.
- **EventBus** is a thin `NotificationCenter` wrapper. Services post events
  (`.conferencesChanged`, `.delegatesChanged`, etc.) after every mutation;
  view controllers subscribe and refresh.
- **Database** wraps the sqlite3 C API behind a thread-safe serial queue
  (GCD). All queries go through it.
- **Schema** applies versioned migrations recorded in `schema_migrations`.
- **Controllers** are MVC-style — each view controller binds its `NSTableView`
  / `NSOutlineView` to one or more services and re-fetches on events.

## Features

- Conferences with name, venue, dates, notes
- Committees per conference, with topic and lifecycle status
- Delegates per committee with country, name, email, chair flag, presence
  (Absent / Present / Present & Voting)
- Sessions per committee with auto-incremented number and open/close lifecycle
- Speakers list per session with ordering, allotted time, "next speaker"
- Three timers in the Session view: current speaker, moderated caucus, and
  unmoderated caucus. Each runs on its own `DispatchSourceTimer`.
- Motions per session (moderated caucus, unmoderated caucus, speakers list,
  move to vote, other) with pass / fail / withdraw
- Roll-call voting with Yes / No / Abstain per delegate, live tally, and a
  full history per session. Pass/fail is decided by simple majority of
  Yes vs No (abstentions ignored).
- Resolutions per committee with title, sponsors, signatories, body, version
  history (`resolution_versions`), and draft / submitted / passed / failed
  status
- Native sidebar with conferences → committees outline and a fixed section
  list (Conferences / Committees / Delegates / Session / Motions / Voting /
  Resolutions)
- Toolbar with quick actions and a search field
- Dark-mode support (no `NSRequiresAquaSystemAppearance`)
- Keyboard shortcuts: ⌘N new conference, ⇧⌘N new committee, ⌘D new delegate,
  ⌘O open session, ⌘K close session, ⌘R start vote, ⌘F focus search,
  ⌘S save resolution draft

## Data storage

The SQLite file is created on first launch at:

```
~/Library/Application Support/MUNApp/mun.sqlite3
```

Delete that file to reset all state.

## Troubleshooting

- **`swift build` can't find sqlite3** — the system header lives in
  `/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/`. Reinstall
  the Command Line Tools (`xcode-select --install`) if the build fails to
  resolve `<sqlite3.h>`.
- **App won't launch (Gatekeeper)** — the build script ad-hoc signs the
  bundle. If you copy it elsewhere, run `xattr -dr com.apple.quarantine
  MUNApp.app` and re-sign with `codesign --force --sign - MUNApp.app`.
