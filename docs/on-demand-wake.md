# On-demand wake (normal sleep + bots)

## Goal

- KeepAwake can sit in the menu bar with **Open at Login**
- Session stays **Off** → Mac uses **normal idle sleep**
- Another app / script / agent turns KeepAwake **On** only while it needs the Mac

## Local bots / scripts

KeepAwake must already be running (login item or Xcode Run).

```bash
./scripts/keepawake-ctl on 60   # awake for 60 minutes
./scripts/keepawake-ctl off     # back to normal sleep
```

`keepawake-ctl` talks to the running app via a distributed notification (does **not** require `keepawake://` to be registered). That matters when you only Run from Xcode.

Optional URL scheme (works after a proper `/Applications` install + at least one launch):

```bash
open 'keepawake://on?minutes=60'
open 'keepawake://off'
```

Confirm:

```bash
pmset -g assertions | grep -i keep
```

## Cloud Grok / Cursor bots

A sleeping Mac does **not** run KeepAwake’s URL handler until the machine wakes.

1. **System Settings → Battery / Energy → Wake for network access** (wording varies by macOS) — allow network activity to wake the Mac.
2. Bot reaches the Mac (SSH, remote desktop, etc.).
3. Bot runs `keepawake-ctl on …` (or `open 'keepawake://on?minutes=…'`).
4. When finished: `keepawake-ctl off`.

KeepAwake does **not** implement Magic Packet / WoL itself; that is an OS / router setting.

## Recommended setup

| Setting | Value |
| --- | --- |
| Open at Login | On |
| Keep Awake session | Off until a bot asks |
| Wake for network access | On (if remote bots should wake the Mac) |
