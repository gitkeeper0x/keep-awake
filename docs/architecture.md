# Architecture

```
┌─────────────────────┐
│  KeepAwake.app      │  SwiftUI MenuBarExtra + icons
│  AwakeKeeper        │  Observable wrapper + Timer
│  IOKitSleepAssertion│  macOS power assertion
│  SMAppLaunchAtLogin │  Login Items (SMAppService)
└──────────┬──────────┘
           │ uses
┌──────────▼──────────┐
│  KeepAwakeCore      │  Pure Swift (SPM)
│  AwakeSession       │  State machine
│  AwakeDuration      │  Spec presets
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
| `AwakeSession` | activate / deactivate / expire / status text |
| `SleepAssertionControlling` | Port for acquire/release |
| `IOKitSleepAssertion` | Real `NoIdleSleep` assertion |
| `AwakeKeeper` | Bridges session → SwiftUI + expiry timer |
