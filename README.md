<p align="center">
  <img src="assets/icon-512.png" width="128" alt="AudioRouterNow">
</p>

# AudioRouterNow

> **Current version: [AudioRouterNow 4](v4/), Swift rewrite, [on the Mac App Store](https://apps.apple.com/app/audiorouternow/id6787215635)**
> Requires macOS 14.4 or later. Developed and tested on Apple Silicon; Intel Macs are not tested. No driver, no admin password, fully sandboxed.
>
> **On macOS 11 through 14.3?** Use the legacy Python/HAL version:
> [v3 (legacy-v3/)](legacy-v3/), currently v3.4.6. Apple Silicon only, still maintained
> for critical fixes.

> **How 4.0.1 came about:** [`docs/v4.0.1/`](docs/v4.0.1/) is the full record of the
> first update after launch. Two defects: a crash, and the system volume being
> applied twice on the device you actually listen on. Every decision with its
> reasoning, the approaches that were discarded and why, two reviews that turned
> out to be wrong, and the one finding that could not be fixed because no unit test
> can reach it.
>
> 4.1.1 is **live on the Mac App Store since 12.12.2026** (build 13). Layout fixes for macOS Tahoe, volume handling for devices with a hardware volume control, known issues listed in the [changelog](CHANGELOG.md). Record in [`docs/v4.1.1/`](docs/v4.1.1/).
>
> 4.1 is **live on the Mac App Store since 26.11.2026** (build 11, submitted 24.11.2026). Scrollable device list, solo button, 255-output limit.
>
> 4.0.1 is **live on the Mac App Store since 13.10.2026** (build 10, submitted to
> App Review on 09.10.2026). Existing installs update through the App Store.

> **How 3.4.6 came about:** [`docs/v3.4.6/`](docs/v3.4.6/) is the same record for v3.
> Two defects that had been in every release since launch and were both invisible from
> outside: the app did not start below macOS 26, and the updater had never started at
> all. Includes the plans as written, the premises that turned out to be wrong, and the
> measurement that is still missing.

---

[![Build Check](https://github.com/mauriciomorkun/AudioRouterNow/actions/workflows/build.yml/badge.svg)](https://github.com/mauriciomorkun/AudioRouterNow/actions/workflows/build.yml)
[![License: GPL-3.0](https://img.shields.io/badge/v3%20License-GPL--3.0-blue.svg)](LICENSE) [![License: Apache-2.0](https://img.shields.io/badge/v4%20License-Apache--2.0-green.svg)](v4/LICENSE)
[![Platform: macOS](https://img.shields.io/badge/Platform-macOS%2011%2B-lightgrey?logo=apple)](https://github.com/mauriciomorkun/AudioRouterNow/releases/latest)
[![Latest Release](https://img.shields.io/github/v/release/mauriciomorkun/AudioRouterNow)](https://github.com/mauriciomorkun/AudioRouterNow/releases/latest)

> **Latest release: [v3.4.6](https://github.com/mauriciomorkun/AudioRouterNow/releases/tag/v3.4.6)**, [Download AudioRouterNow.dmg](https://github.com/mauriciomorkun/AudioRouterNow/releases/download/v3.4.6/AudioRouterNow.dmg)

**Play macOS system audio through every output at once, speakers, headphones, and interfaces together.**

AudioRouterNow is a free, open-source macOS menu bar app. It sends one audio source to every output simultaneously. One click, your volume keys keep working, your setup survives reboots, no restarts, no Terminal, no external tools.

> Built by [Mauricio Morkun](https://audiorouternow.mauriciomorkun.com) · Free forever · [Support via ☕](https://www.buymeacoffee.com/mauriciomorkun)

![AudioRouterNow menu showing two active outputs simultaneously](docs/screenshot.png)

![AudioRouterNow demo, selecting multiple outputs in real time](docs/demo.gif)

---

## What it does

macOS only routes system audio to one output at a time. AudioRouterNow breaks that limitation:

- Send system audio to **Out 1/2 and Out 3/4 simultaneously** on a multi-output interface
- Route to **multiple interfaces at once**, e.g. a USB interface + built-in speakers at the same time
- Auto-detects all connected audio interfaces and their channel counts
- Hot-plug: plug in a new interface → it appears in the menu instantly
- Works with USB, Thunderbolt, HDMI, and internal audio
- **Your volume keys keep working**, unlike a Multi-Output Device in Audio MIDI Setup, which disables them
- **Outputs stay in sync automatically**, drift compensation and hardware-latency alignment keep every output time-aligned without any manual setup

---

## How it works

AudioRouterNow uses a **custom HAL audio driver** (Apple AudioServerPlugin), no kernel extension, no security approval, no restart required.

```
macOS System Audio
      │
      ▼
  AudioRouterNow.driver        ← virtual HAL device (no kext, no restart needed)
      │  shared-memory ring buffer (lock-free, ~170 ms max latency)
      ▼
  AudioRouterNowHelper (C)      ← native daemon, reads ring, fans out audio
      │  control: JSON socket ~/.audiorouter/audiorouter.config.sock
      ├──► USB Interface (Komplete Audio 6, Focusrite, ...)
      ├──► HDMI/DisplayPort Monitor (BenQ, LG, ...)
      └──► Built-in Speakers

  Menu bar app (Python/rumps) ──── controls ────► Helper socket
```

---

## Features

- **Menu bar interface**, click `🎛️`, check the outputs you want, done
- **Multi-output routing**, any number of devices simultaneously
- **Cross-interface**, route to outputs across different devices at the same time
- **Channel pair selection**, for multi-channel interfaces, choose exactly which output pair to use (Out 1-2, Out 3-4, Out 5-6…) via submenu
- **Hot-plug detection**, devices appear and disappear in real time
- **Remembers your setup**, selected outputs and channel pairs are restored on next launch
- **One-click system audio switch**, switches macOS system output to Audio Router natively (CoreAudio, no AppleScript)
- **Volume keys stay working**, unlike a Multi-Output Device in Audio MIDI Setup, which strips the keyboard volume keys. You never lose them with AudioRouterNow
- **Automatic output sync**, drift compensation and hardware-latency alignment run automatically, no checkbox to tick. Audio MIDI Setup requires you to set the drift-correction checkbox yourself
- **No external tools**, no Homebrew, no SwitchAudioSource, no Terminal

---

## Requirements

- **v4 (App Store):** macOS 14.4 or later. Developed and tested on Apple Silicon; Intel Macs are not tested (the binary is built universal).
- **v3 (legacy):** macOS 11 (Big Sur) or later. Apple Silicon only; Intel Macs are not supported.

---

## Installation

### v4 (current, macOS 14.4+, tested on Apple Silicon)

**Option A, Mac App Store**

[Download AudioRouterNow on the Mac App Store](https://apps.apple.com/app/audiorouternow/id6787215635)

No driver installation, no admin password, fully sandboxed.

**Option B, CLI via `mas`**

```sh
brew install mas
mas install 6787215635
```

### v3 (legacy, macOS 11–14.3, Apple Silicon)

> The Homebrew tap and direct download point to v3.4.6 (legacy). v4 is App Store only and cannot be distributed as a Homebrew Cask.

**Option C, Direct download**

1. Download [`AudioRouterNow.dmg` (v3.4.6)](https://github.com/mauriciomorkun/AudioRouterNow/releases/download/v3.4.6/AudioRouterNow.dmg) from [Releases](https://github.com/mauriciomorkun/AudioRouterNow/releases/latest)
2. Open the DMG and drag the app to Applications
3. Launch the app, macOS will ask for your password once to install the audio driver
4. `🎛️` appears in your menu bar, you're done

No Terminal. No restart. No security approval.

**Verify the download (optional)**

```sh
shasum -a 256 ~/Downloads/AudioRouterNow.dmg
# Expected (v3.4.6):
# c97b1bfb6b9ec6238f642821922f20bb549b99b05f588168e810a836d883a3c4
```

**Option D, Homebrew Cask (v3 only)**

```sh
brew install --cask mauriciomorkun/tap/audiorouternow
```

---

## What gets installed

AudioRouterNow installs the following components (requires admin password once):

| Component | Location | Purpose |
|-----------|----------|---------|
| HAL Audio Driver | `/Library/Audio/Plug-Ins/HAL/AudioRouterNow.driver` | Virtual audio device |
| Native Helper | Inside driver bundle | Reads audio ring buffer, routes to outputs |
| Configuration | `~/.audiorouter/config.json` | Your saved settings |
| Logs | `~/Library/Logs/AudioRouterNow/` | Troubleshooting |

No LaunchAgent is installed, the menu bar app manages the helper directly.

---

## Usage

1. Click `🎛️` in the menu bar
2. Click **"System Audio → Audio Router"** to make Audio Router the macOS system output
3. Check the output devices you want to route to, routing starts automatically the moment a device is selected
4. Audio now plays through all selected outputs simultaneously
5. Uncheck a device to stop routing to it; check another to add it on the fly

---

## Troubleshooting

**No sound?**
1. Check that "Audio Router" is selected as System Output (System Settings → Sound)
2. Make sure at least one output device is checked in the menu
3. Look for the status indicator at the top of the menu, it shows exactly what's missing

**"Helper not responding" in menu?**
Click the status line to restart the helper. If it persists, quit and relaunch the app.

**Latency / sync issues?**
AudioRouterNow uses a ~170 ms ring buffer for stability. It is not suitable for live monitoring use cases.

**Logs:**
- App log: `~/.audiorouter/logs/audiorouter.log`
- Helper log: `~/Library/Logs/AudioRouterNow/`

---

## Known Issues

- **Monitor hot-plug audio gap**: When a display with built-in audio (e.g. USB-C monitors)
  is connected or disconnected, the system may re-initialize audio routing causing a brief
  (~43ms) gap. This is expected behaviour due to macOS audio device enumeration.
  Fixed in v3.2.0+ with tombstone slot architecture.
- **Bluetooth output sync**: When routing to both Bluetooth (e.g. AirPods) and wired outputs
  simultaneously, the two streams may not be perfectly time-aligned due to inherent Bluetooth
  latency (~100–300 ms). The behaviour differs between versions:
  - **v3** (Python/HAL): no drift compensation. The Bluetooth and wired streams can slowly
    diverge, and this remains a known limitation. For music-only listening it is generally
    not noticeable; for video playback lip sync may be slightly off.
  - **v4** (Swift/Process Tap): automatic drift compensation is implemented
    (`DelayLine.swift`, `DeviceLatency.swift`, `kAudioSubDeviceDriftCompensationKey`).
    Each device's hardware latency is measured and the faster outputs are delayed to match
    the slowest, so all outputs are held in sync. Bluetooth is never the clock master
    (USB/Thunderbolt rank 0, Bluetooth rank 4). The result for Bluetooth is close but not
    lab-tight: the ~100–300 ms of latency inherent to Bluetooth is drift-compensated but
    not sample-tight, and no software can eliminate it entirely.
- **macOS 14.4+ only for v4**: AudioRouterNow v4 (App Store) requires macOS 14.4+
  due to the Process Taps API (`CATapDescription`). v3 continues to support macOS 11+.

---

## Uninstall

Use the **Uninstall AudioRouterNow** option in the Help menu for a complete removal.

This removes: HAL driver, helper binary, config files, and logs. You'll need to enter your admin password once.

---

## Coming from BlackHole?

AudioRouterNow was built as a free, open-source alternative:

| | BlackHole | AudioRouterNow |
|---|---|---|
| License | GPL-3.0 | **Apache 2.0** (v4) / GPL-3.0 (v3) |
| Kernel Extension | Yes | **No** |
| Security approval | Yes, manual | **No** |
| System restart | Yes | **No** |
| External tools | Yes (SwitchAudioSource) | **No** |
| Multiple interfaces | No | **Yes** |
| N-channel routing | No | **Yes** |
| Hot-plug | No | **Yes** |
| Volume keys | Lost with Multi-Output Device | **Always kept** |
| Output sync / drift | Manual (checkbox) | **Automatic** |

No kernel extension. No restart. No runtime dependencies on Homebrew, SwitchAudioSource, or any external tool. Just drag, drop, and route.

---

## Build from source

**Requirements:** Xcode Command Line Tools (`xcode-select --install`), and the
[python.org](https://www.python.org/downloads/macos/) 3.13 framework build at
`/Library/Frameworks/Python.framework/Versions/3.13`. Homebrew Python is not
interchangeable here: it compiles against the build machine's own macOS, which
produces an app that will not start on older systems. `build.sh` checks for the
pinned interpreter and aborts if it is missing.

```bash
# 1. Build and install the HAL driver
cd driver
make
sudo make install && sudo make reload

# 2. Build the native helper (C daemon)
cd ../helper
make
# Produces ./AudioRouterNowHelper, the menu bar app launches this directly

# 3. Run the Python menu bar app
cd ../engine
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python menu_bar_app.py
```

Build a standalone `.app` + DMG installer:

```bash
cd installer && ./build.sh
# Output: ~/Desktop/AudioRouterNow.dmg
```

> The HAL driver must be built first, run `make` in the `driver/` directory before running `build.sh`.

---

## Project structure

```
AudioRouterNow/
├── driver/                     ← HAL audio driver (C, Universal Binary)
│   └── src/AudioRouterNowDriver.c
├── helper/                     ← Native audio routing daemon (C)
│   ├── AudioRouterNowHelper.c  ← Reads SHM ring, fans out to outputs
│   ├── shared_ring.h           ← Lock-free shared-memory ring buffer
│   ├── Makefile                ← Helper build
│   └── com.audiorouter.now.helper.plist
├── engine/                     ← Python menu bar app
│   ├── menu_bar_app.py         ← Menu bar widget (rumps)
│   ├── helper_client.py        ← Talks to the C helper over JSON socket
│   ├── audio_device_control.py ← CoreAudio device control + system output switch
│   ├── device_manager.py       ← Device discovery + hot-plug
│   ├── config.py               ← Persistent config
│   ├── first_launch.py         ← Auto-installer (no Terminal)
│   └── cli.py                  ← CLI for testing
└── installer/                  ← PyInstaller + DMG build
    ├── build.sh
    └── AudioRouterNow.spec
```

---

## Privacy

AudioRouterNow collects **no data** about you or your system:

- No telemetry, no analytics, no crash reporting
- No network connections of any kind
- Configuration is stored locally in `~/.audiorouter/`, never transmitted
- The app bundle includes OpenSSL libraries as an indirect Python runtime dependency, they are **not used for any network communication**

---

## Support

AudioRouterNow is free and will stay free.  
If it saves you time, you can [buy me a coffee ☕](https://www.buymeacoffee.com/mauriciomorkun), entirely optional.

**Crypto donations:**  
`BTC` bc1qaa58vwf5d70rve7fp6svlygupkx6tf37g2qujt  
`ETH` 0x72BEd7d6db5ffEDbd306196f3300FCDaa44a207f *(Base / Arbitrum preferred)*  
`SOL` E93EUW1XoUsqjR3ifvydJv93dkc7SoRt2UBdkGbfMTMN

---

## Third-party licenses

Bundled open-source components and their licenses: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)

---

## License

- **AudioRouterNow v4** (Swift / App Store), Apache License 2.0, see [v4/LICENSE](v4/LICENSE)
- **AudioRouterNow v3** (Python / HAL, legacy), GPL-3.0, see [LICENSE](LICENSE)
