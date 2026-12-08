# On-demand wake (normal sleep + bots)

## Important: two steps

KeepAwake **cannot** wake a fully sleeping Mac by itself. While asleep, the app is frozen.

| Step | Who does it |
| --- | --- |
| 1. Wake the Mac | macOS (**Wake for network access**) + network traffic (SSH, etc.) |
| 2. Stay awake | KeepAwake assertion (launch, `ctl`, or 30 minutes after wake) |

## Recommended bot setup

1. **Open at Login** — On  
2. Launch starts **Until turned off**. Use **Turn Off** when the Mac should sleep normally.  
3. If the session is off and the Mac wakes, KeepAwake turns on for 30 minutes.  
4. System Settings → **Wake for network access** → **Always**  
5. **Remote Login (SSH)** — On  

Flow:

```
App opens → Until turned off
    → Turn Off → Mac can sleep normally
    → Grok/bot opens SSH (or other network access)
    → macOS wakes Mac
    → if KeepAwake was off, it stays awake 30 minutes
    → after 30m (or Turn Off) → normal sleep again
```

## Local CLI (Mac already awake)

```bash
./scripts/keepawake-ctl on 60
./scripts/keepawake-ctl off
```

Writes `~/Library/Application Support/KeepAwake/command.json`.

## Test network wake (from another device)

With the Mac asleep:

```bash
ssh <you>@<mac-ip>
# Mac should wake. If KeepAwake was off, pmset will show a new KeepAwake assertion.
pmset -g assertions | grep -i keep
```

If SSH never connects while asleep: try **Ethernet** (Wi‑Fi wake is flaky), confirm same LAN/VPN, and that Remote Login is enabled.

## What does not work

- Cloud bot with **no** network path to your Mac  
- Expecting `keepawake-ctl` alone to wake a sleeping Mac from the cloud  
- Lid closed on battery (often sleeps regardless)
