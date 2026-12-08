# TDD workflow

KeepAwake is developed **test-first on `KeepAwakeCore`**.

## Cycle

1. **Spec** — add or update a requirement row in [`SPEC.md`](../SPEC.md).
2. **Red** — write a failing unit test under `Tests/KeepAwakeCoreTests/`.
3. **Green** — change only `Sources/KeepAwakeCore/` until `swift test` passes.
4. **Refactor** — clean Core; keep tests green.
5. **Wire** — update the macOS app (`KeepAwake/`) only after Core is green.

## Commands

```bash
swift test                 # Core unit tests (required)
swift test --filter AwakeSessionTests
```

On Mac, after Core is green:

```bash
open KeepAwake/KeepAwake.xcodeproj
# ⌘U not required for Core; app is manual/UI
```

## Rules

- Do **not** put IOKit or SwiftUI in unit tests.
- Inject `SleepAssertionControlling` and `now:` for time.
- Prefer exact `statusText` assertions over loose `contains`.
- App-only polish (icons, shortcuts) does not need a Core test; behavior that changes sleep state does.

## Current coverage

- Duration presets, titles, intervals (B4)
- Off / indefinite / timed activate (B1, B2, B5, B9)
- Deactivate + reactivate release (B6)
- Expiry via `expireIfNeeded` (B5)
- Acquire failure → off + error (B10)
- Open at Login enable/disable + failure keeps prior state (B11, B13)
