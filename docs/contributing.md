# Contributing

## Setup

- macOS 13+ and Xcode 15+ for the menu bar app
- Swift 5.9+ (`swiftly` or Xcode toolchain) for Core tests

```bash
git clone <this-repo>
cd keep-awake
swift test
open KeepAwake/KeepAwake.xcodeproj
```

## Layout

| Path | Purpose |
| --- | --- |
| `SPEC.md` | Compact product spec (source of truth) |
| `Sources/KeepAwakeCore/` | Tested domain logic |
| `Tests/KeepAwakeCoreTests/` | Unit tests |
| `KeepAwake/` | macOS menu bar app |
| `scripts/keep-awake.sh` | `caffeinate -i` CLI fallback |
| `scripts/export-app.sh` | Release `.app` packed as `dist/KeepAwake.dmg` |
| `docs/` | Architecture + TDD + this guide |

## Pull requests

1. Spec change (if behavior changes)
2. Failing test → green Core
3. App wiring if needed
4. `swift test` green
5. Short PR description linking the SPEC IDs (e.g. B5)

## Style

- Prefer small, named types over large god objects
- No new third-party dependencies without discussion
