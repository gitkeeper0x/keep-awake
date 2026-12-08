# KeepAwake

Menu bar app for macOS that keeps the **system** awake while the **display may sleep** and the **screen may lock**.

Built with **TDD** on a pure Swift core (`KeepAwakeCore`). See [`SPEC.md`](SPEC.md).

## Quick start (Mac app)

1. In Xcode use **File → Open** and select **`KeepAwake/KeepAwake.xcodeproj`**  
   (or `KeepAwake.xcworkspace` at the repo root).  
   Do **not** open only `Package.swift` — that builds the library; ⌘R will do nothing.
2. Toolbar scheme: **KeepAwake** · destination: **My Mac**
3. Run (⌘R) — in Debug you should see **KeepAwake in the Dock** and a cup in the menu bar
4. The session starts on **Until turned off**. Choose **Turn Off** for normal sleep, or another duration from **Keep Awake**.
5. Optional: **Open at Login** so KeepAwake launches after restart and turns itself on again

**On-demand (bots):** opening KeepAwake holds the Mac awake until you turn it off. If you turn it off and the Mac later wakes, it stays awake for 30 minutes. See [`docs/on-demand-wake.md`](docs/on-demand-wake.md).

For a reliable Login Item, build **Release**, copy `KeepAwake.app` into `/Applications`, then enable **Open at Login** (uses `SMAppService`).


## Tests (TDD)

```bash
swift test
```

Core unit tests cover durations, launch and wake defaults, session state, expiry, assertion failures, and Open at Login. Workflow: [`docs/tdd.md`](docs/tdd.md).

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
