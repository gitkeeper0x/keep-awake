# KeepAwake

Menu bar app for macOS that keeps the **system** awake while the **display may sleep** and the **screen may lock**.

Built with **TDD** on a pure Swift core (`KeepAwakeCore`). See [`SPEC.md`](SPEC.md).

## Quick start (Mac app)

1. In Xcode use **File → Open** and select **`KeepAwake/KeepAwake.xcodeproj`**  
   (or `KeepAwake.xcworkspace` at the repo root).  
   Do **not** open only `Package.swift` — that builds the library; ⌘R will do nothing.
2. Toolbar scheme: **KeepAwake** · destination: **My Mac**
3. Run (⌘R) — in Debug you should see **KeepAwake in the Dock** and a cup in the menu bar
4. **Keep Awake** → pick a duration *(or leave Off for normal sleep)*
5. Optional: **Open at Login** so KeepAwake launches after restart

**On-demand (bots):** leave the session Off, enable **Stay Awake After Wake (30m)** + macOS **Wake for network access**. Network/SSH wakes the Mac; KeepAwake then holds it. See [`docs/on-demand-wake.md`](docs/on-demand-wake.md).

For a reliable Login Item, build **Release**, copy `KeepAwake.app` into `/Applications`, then enable **Open at Login** (uses `SMAppService`).


## Tests (TDD)

```bash
swift test
```

18 Core unit tests cover durations, session state, expiry, assertion failures, and Open at Login. Workflow: [`docs/tdd.md`](docs/tdd.md).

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
