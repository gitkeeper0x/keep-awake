# KeepAwake — Compact Spec

## Goal

Menu bar utility that keeps a Mac’s **system** from idle-sleeping while the **display may sleep** and the **screen may lock**.

## Non-goals

- Prevent display sleep (no `NoDisplaySleep`)
- Force awake with lid closed on battery
- Cross-platform support
- Account sync / iCloud
- Magic-packet / firmware Wake-on-LAN implementation inside KeepAwake (use macOS **Wake for network access**)

## Behavior

| ID | Requirement |
| --- | --- |
| B1 | Opening the app turns on **Until turned off** |
| B2 | Activating creates a `PreventUserIdleSystemSleep` assertion |
| B3 | Display sleep and screen lock remain allowed while active |
| B4 | Durations: indefinite, 15m, 30m, 1h, 2h, 4h |
| B5 | Timed sessions auto-deactivate at expiry |
| B6 | Manual **Turn Off** releases the assertion immediately |
| B7 | Quit releases any active assertion |
| B8 | Menu bar shows the Dock cup with no tile. Steam is hidden when off and drawn heavier when on |
| B9 | Status copy reflects off / indefinite / time remaining |
| B10 | Assertion failure surfaces an error; state stays off |
| B11 | Menu shows **Open at Login** only while it is not registered; choosing it registers via `SMAppService` |
| B12 | App ships a branded App Icon (Finder, Login Items, Dock if shown) |
| B21 | **Close** on the Dock icon hides that icon and the menu shows **Show Icon**. **Show Icon** brings the Dock icon back. The menu bar app keeps running, and an awake session stays on |
| B13 | Launch-at-login failure surfaces an error; previous login state is kept |
| B14 | With Open at Login + session **off**, Mac uses normal idle sleep |
| B15 | External request `keepawake://on` (optional `minutes`) activates a session |
| B16 | External request `keepawake://off` deactivates |
| B17 | CLI `scripts/keepawake-ctl` writes `command.json` for the running app |
| B18 | Invalid external requests are ignored (no crash, state unchanged) |
| B19 | After system wake, if the session is off, KeepAwake turns on for 30 minutes |
| B20 | On system wake, pending `command.json` is consumed immediately |

## On-demand wake model

```
App opens → Until turned off
        │
        │  user chooses Turn Off
        ▼
Normal sleep (session off, app still running)
        │
        │  network (SSH) — macOS Wake for network access
        ▼
Mac wakes → if session was off, KeepAwake holds 30m
        │
        ▼
expiry / Turn Off → normal sleep again
```

KeepAwake never magic-wakes a sleeping Mac; macOS network wake must happen first.

## Architecture

```
KeepAwake (App)  →  KeepAwakeCore (pure logic)  →  SleepAssertionControlling
                         ↑ tests                 →  LaunchAtLoginControlling
                                                 ↑ IOKit / SMAppService (macOS)
```

- **Core** owns duration model, session state, status text, expiry rules, login-toggle controller.
- **App** owns SwiftUI `MenuBarExtra`, icons, IOKit, and `SMAppService`.
- **Tests** target Core only; no UI, IOKit, or ServiceManagement in unit tests.

## TDD rule

1. Write or update a failing Core test for the behavior.
2. Implement the minimum Core change to pass.
3. Wire the app only after Core is green.
4. Do not add app/UI code for untested Core behavior.

## Acceptance

- `swift test` (package) passes on a machine with Swift 5.9+.
- Manual: activate indefinite → Mac stays awake with display off; Turn Off → idle sleep returns.
- Manual: launch or log in → session is **Until turned off**. **Turn Off** allows normal sleep. After a later wake, a 30-minute session starts only if KeepAwake was off.
- App Icon and menu bar cup icon render in Finder / menu bar. Steam is visible only while the session is on.
- `./scripts/export-app.sh` on a Mac produces `dist/KeepAwake.dmg`.
