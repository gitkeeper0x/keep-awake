# KeepAwake

Menu bar app for macOS that keeps your Mac awake for work, downloads, and remote sessions — while still letting the **display sleep** and the **screen lock**.

## What it does

| Behavior | Allowed? |
| --- | --- |
| System idle sleep | Blocked while KeepAwake is on |
| Display sleep | Yes |
| Screen lock | Yes |
| Clamshell / lid sleep on battery | macOS may still sleep when the lid is closed |

It uses the same kind of IOKit assertion as `caffeinate -i` (`PreventUserIdleSystemSleep`).

## Requirements

- macOS 13 Ventura or later
- Xcode 15+ (to build the app)

## Build & run (menu bar app)

1. Open `KeepAwake/KeepAwake.xcodeproj` in Xcode.
2. Select the **KeepAwake** scheme and your Mac as the run destination.
3. Press **Run** (⌘R).

A cup icon appears in the menu bar:

- **Keep Awake** → choose a duration (15 minutes through 4 hours, or until turned off)
- **Turn Off** → release the assertion so the Mac can sleep normally
- Filled cup = active; outline cup = off

To keep it in `/Applications` after a Release build:

```bash
cd KeepAwake
xcodebuild -scheme KeepAwake -configuration Release -derivedDataPath build
open build/Build/Products/Release/KeepAwake.app
```

Optional: drag `KeepAwake.app` into **System Settings → General → Login Items** so it starts at login.

## Quick CLI (no Xcode)

If you just need the behavior right now:

```bash
./scripts/keep-awake.sh          # until Ctrl+C
./scripts/keep-awake.sh 3600     # one hour
```

This wraps `caffeinate -i` and matches the app’s sleep policy.

## Project layout

```
KeepAwake/                 SwiftUI menu bar app (Xcode project)
  KeepAwake/
    KeepAwakeApp.swift     Menu bar entry point
    AwakeKeeper.swift      IOKit power assertion + timers
    MenuBarContent.swift   Menu UI
scripts/keep-awake.sh      caffeinate helper
```
