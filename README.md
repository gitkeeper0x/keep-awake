# KeepAwake

Menu bar app for macOS that keeps the **system** awake while the **display may sleep** and the **screen may lock**.

Built with **TDD** on a pure Swift core (`KeepAwakeCore`). See [`SPEC.md`](SPEC.md).

## Quick start (Mac app)

1. Open `KeepAwake/KeepAwake.xcodeproj` in Xcode 15+
2. Run (⌘R) — cup icon appears in the menu bar
3. **Keep Awake** → pick a duration

## Tests (TDD)

```bash
swift test
```

14 Core unit tests cover durations, session state, expiry, and assertion failures. Workflow: [`docs/tdd.md`](docs/tdd.md).

## CLI fallback

```bash
./scripts/keep-awake.sh        # until Ctrl+C
./scripts/keep-awake.sh 3600   # one hour
```

Uses `caffeinate -i` (same sleep policy as the app).

## Docs

| Doc | Contents |
| --- | --- |
| [`SPEC.md`](SPEC.md) | Compact product spec |
| [`docs/architecture.md`](docs/architecture.md) | Layers and ports |
| [`docs/tdd.md`](docs/tdd.md) | Red → green → wire |
| [`docs/contributing.md`](docs/contributing.md) | Setup and PR expectations |

## Requirements

- macOS 13 Ventura+ (app)
- Swift 5.9+ (`swift test`)
