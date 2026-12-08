# Architecture

```
┌─────────────────────┐
│  KeepAwake.app      │  SwiftUI MenuBarExtra + icons
│  AwakeKeeper        │  Observable wrapper + Timer + Dock visibility
│  MenuBarGlyph       │  Cup; steam only while the session is on
│  IOKitSleepAssertion│  macOS power assertion
│  SMAppLaunchAtLogin │  Login Items (SMAppService)
└──────────┬──────────┘
           │ uses
┌──────────▼──────────┐
│  KeepAwakeCore      │  Pure Swift (SPM)
│  AwakeSession       │  State machine
│  AwakeDuration      │  Spec presets
│  AppDefaults        │  Launch duration + wake policy
│  MenuChrome         │  Steam and Show Icon visibility
│  WakePolicy         │  30m after wake when the session is off
│  LaunchAtLogin…     │  Login toggle controller + port
│  SleepAssertion…    │  Port (protocol)
└─────────────────────┘
           ▲
           │ tested by
┌──────────┴──────────┐
│ KeepAwakeCoreTests  │  FakeSleepAssertion
└─────────────────────┘
```

## Why this split

- Core has no AppKit/IOKit, so `swift test` runs on Linux CI and Mac.
- App owns platform side effects only.
- New behavior lands as a Core test first (see [tdd.md](tdd.md)).

## Key types

| Type | Role |
| --- | --- |
| `AwakeDuration` | Spec presets + titles + intervals |
| `AppDefaults` | **Until turned off** on launch; default wake policy |
| `WakePolicy` | 30 minutes after wake only when the session is off |
| `AwakeSession` | activate / deactivate / expire / status text |
| `SleepAssertionControlling` | Port for acquire/release |
| `IOKitSleepAssertion` | Real `NoIdleSleep` assertion |
| `MenuChrome` | Steam follows the session; **Show Icon** follows a hidden Dock icon |
| `AwakeKeeper` | Bridges session → SwiftUI, expiry timer, and Dock show/hide |
