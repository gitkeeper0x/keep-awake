# On-demand wake (normal sleep + bots)

## Important: two steps

KeepAwake **cannot** wake a fully sleeping Mac by itself. While asleep, the app is frozen.

| Step | Who does it |
| --- | --- |
| 1. Wake the Mac | macOS (**Wake for network access**) + network traffic (SSH, etc.) |
| 2. Stay awake | KeepAwake assertion (`ctl` or **Stay Awake After Wake**) |

## Recommended bot setup

1. **Open at Login** — On  
2. Keep Awake session — **Off** (normal sleep)  
3. **Stay Awake After Wake (30m)** — On  
4. System Settings → **Wake for network access** → **Always**  
5. **Remote Login (SSH)** — On  

Flow:

```
Mac sleeps normally
    → Grok/bot opens SSH (or other network access)
    → macOS wakes Mac
    → KeepAwake sees wake → stays awake 30 minutes
    → bot can work
    → after 30m (or ctl off) → normal sleep again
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
# Mac should wake. If Stay Awake After Wake is on, pmset will show KeepAwake.
pmset -g assertions | grep -i keep
```

If SSH never connects while asleep: try **Ethernet** (Wi‑Fi wake is flaky), confirm same LAN/VPN, and that Remote Login is enabled.

## What does not work

- Cloud bot with **no** network path to your Mac  
- Expecting `keepawake-ctl` alone to wake a sleeping Mac from the cloud  
- Lid closed on battery (often sleeps regardless)
