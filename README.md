<div align="center">

<img src="docs/images/icon.png" width="112" alt="ModelNap icon">

# ModelNap

**Let idle local LLMs sleep. Get your Mac's memory back.**

**English** · [Español](README.es.md)

<a href="https://www.producthunt.com/products/modelnap?embed=true&utm_source=badge-featured&utm_medium=badge&utm_campaign=badge-modelnap" target="_blank" rel="noopener noreferrer"><img alt="ModelNap - Your local AI, on only when you use it | Product Hunt" width="250" height="54" src="https://api.producthunt.com/widgets/embed-image/v1/featured.svg?post_id=1262618&theme=light&t=1790524110379"></a>

[![Version](https://img.shields.io/badge/version-1.4.0-047857?style=flat-square)](https://github.com/eriktaveras/modelnap/releases/latest)
![macOS](https://img.shields.io/badge/macOS-14%2B-111?style=flat-square&logo=apple&logoColor=white)
![Architecture](https://img.shields.io/badge/Apple%20Silicon%20%7C%20Intel-universal-111?style=flat-square)
![Swift](https://img.shields.io/badge/Swift-AppKit%20%2B%20SwiftUI-F05138?style=flat-square&logo=swift&logoColor=white)
![Notarized](https://img.shields.io/badge/Apple-signed%20%26%20notarized-34D399?style=flat-square&logo=apple&logoColor=white)
![Languages](https://img.shields.io/badge/languages-EN%20%7C%20ES-5C6B64?style=flat-square)
[![MIT License](https://img.shields.io/badge/license-MIT-047857?style=flat-square)](LICENSE)
[![Build](https://img.shields.io/github/actions/workflow/status/eriktaveras/modelnap/build.yml?branch=main&style=flat-square&label=build)](https://github.com/eriktaveras/modelnap/actions/workflows/build.yml)

[Website](https://modelnap.com) ·
[Download](https://github.com/eriktaveras/modelnap/releases/latest) ·
[Features](#-features) ·
[Install](#-install) ·
[How it works](#%EF%B8%8F-how-it-works) ·
[Development](#%EF%B8%8F-development) ·
[Contributing](#-contributing)

<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-en-dark.png">
  <img src="docs/images/hero-en-light.png" width="820" alt="ModelNap panel open from the menu bar, showing the loaded model, the Mac's memory and the settings">
</picture>

</div>

<br>

## Why?

A 20–30 GB local model stays in RAM even when you're not using it. Turning Ollama off isn't obvious either:
it depends on how it was installed, and if you do it the wrong way, macOS starts it again on its own.
**ModelNap** lets the model sleep when you don't need it and gives you one-click control over Ollama, no Terminal required.

## ✨ Features

| | Feature | Details |
|:-:|---|---|
| ⏻ | **Turn on and off** | A button in the panel, or **⌥⌘O** from any app. |
| 🔍 | **Detects your install** | Ollama.app, `brew services`, your own LaunchAgent or a manual `ollama serve`. It stops Ollama the same way it starts. |
| 🧹 | **Frees idle memory** | After 5, 15, 30 or 60 minutes without generating, it unloads the model. Ollama stays on and reloads it with the next message. |
| 🌊 | **Splash too** | Turns [Splash](https://github.com/incoai/splash) (Inco AI) on and off, shows its real memory, unloads Ollama's models before starting it and stops it when idle if you want. |
| 📊 | **Mac memory** | RAM in use (same calculation as Activity Monitor), how much of it is the model, and the system's memory pressure. |
| 🗂️ | **Installed models** | Size, quantization and *vision* / *tools* tags. Load or free any of them in one click. |
| 🟢 | **Status at a glance** | The logo in the menu bar, with a green, amber or no dot. |
| 🌍 | **English and Spanish** | Follows the system language, or pick one in Settings. |
| 🌗 | **Light and dark** | Matches your macOS appearance. |
| 🔒 | **Private** | Only talks to Ollama on your Mac. No accounts, no telemetry, no analytics. |
| 🧾 | **Open source** | MIT licensed: you can check exactly what it does. |

## 📥 Install

1. Download **`ModelNap-1.2.1.dmg`** from [Releases](https://github.com/eriktaveras/modelnap/releases/latest).
2. Open it and drag the app to **Applications**.
3. Launch it: it shows up in the **menu bar, top right**.

<p align="center">
  <img src="docs/images/installer.png" width="560" alt="Installer window: drag ModelNap to Applications">
</p>

> [!NOTE]
> The app and the installer are **signed with a Developer ID and notarized by Apple**, so they open without Gatekeeper warnings.
> To verify the download: `shasum -a 256 -c ModelNap-1.2.1.dmg.sha256`

**Requirements:** macOS 14 Sonoma or later · Apple Silicon or Intel · [Ollama](https://ollama.com/download) installed.

## 🧭 Usage

### In the menu bar

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/menubar-en-dark.png">
  <img src="docs/images/menubar-en-light.png" width="520" alt="Icon states: on, starting or stopping, off">
</picture>

| Action | Result |
|---|---|
| **Click** the icon | Opens the panel |
| **Right-click** | Turn on/off, view the Ollama log, open at login, *About*, quit |
| **⌥⌘O** | Turns Ollama on or off from any app |

### Settings

From the gear in the panel:

- **Ollama** — unload the model when idle (never, 5, 15, 30 or 60 min) and, if you have both Ollama.app and a
  LaunchAgent, which one to start with.
- **Splash** — stop it when idle (never, 15, 30, 60 min or 2 h; it's separate because Splash doesn't come back on
  its own), unload Ollama first, and the model to serve.
- **General** — the ⌥⌘O shortcut, open at login (the app asks the first time and never adds itself) and language.
- Links to the Ollama and Splash logs.

## ⚙️ How it works

### Stopping Ollama the right way

Killing the process doesn't always work: a LaunchAgent with `KeepAlive` brings it right back. ModelNap detects the
mechanism and uses its own.

| If Ollama comes from… | Stop | Start | Verified |
|---|---|---|:-:|
| **Ollama.app** (ollama.com) | Asks it to quit, `SIGTERM` after 2 s (0.34 refuses quit requests from other apps) | Opens the app | ✅ 0.34.4 |
| **`brew services`** or your own LaunchAgent | `launchctl bootout` | `launchctl bootstrap` | ✅ |
| **Manual `ollama serve`** | `SIGTERM` to the server | Launches `ollama serve` | ✅ |
| **Not installed** | — | Opens ollama.com/download | ✅ |

Detection order: running Ollama.app → loaded LaunchAgent → standalone `ollama serve` → whatever is installed.
While Ollama is off, it uses the one picked in Settings or, failing that, the last one it was running with
(remembered across launches).

### Detecting an idle model

Ollama doesn't expose when the last request happened. Each loaded model runs in an `ollama runner` process that
only uses CPU while it's working:

| Measurement (gemma4 26B, Apple M5 Pro) | Runner CPU time |
|---|---:|
| 30 s idle | +0.06 s |
| Generating 104 tokens | +0.99 s |

Every 2.5 s the app adds up the runners' CPU time (`proc_pid_rusage`). If it grows by more than **0.08 s**, or the
loaded model changes, that counts as activity. The logic lives in [`IdleTracker`](Sources/Activity.swift) and is covered by tests.

### Splash

[Splash](https://github.com/incoai/splash) serves one model at a time on `127.0.0.1:8000` and doesn't load or unload
models: `splash serve --model …` takes the memory when it starts and gives it back when it quits. So freeing
Splash means stopping it (`SIGINT`, like Ctrl+C). Two things work differently from Ollama:

- **Memory:** its weights are mapped from the model files, so they show up as file cache, not as app memory, in
  Activity Monitor. ModelNap reads the real figure from Splash's `/status` and adds it to the memory bar.
- **Idle:** generating barely uses CPU (~0.03 s every 2.5 s, the work runs on the GPU), so the runner trick doesn't
  apply. It counts requests from `/status` instead ([`SplashActivity`](Sources/Splash.swift), covered by tests).

It needs about 21 GB free to start. If there isn't enough, the panel says how much it needs and how much is free.

### Why it isn't on the Mac App Store

The App Store requires **App Sandbox**. We measured it with the sandbox on: `launchctl` returns *Bad request*,
signals to other processes fail with `EPERM`, and quitting another app is refused. Reading Ollama's state through
the API works, but stopping it doesn't. That's why ModelNap ships signed and notarized outside the store.

## 🌍 Languages

The interface is available in **English** and **Spanish** (the base language). It follows your macOS language by
default, or you can set it in **Settings › Language**.

<p align="center">
  <img src="docs/images/panel-es.png" width="270" alt="Panel in Spanish">
</p>

Translations live in `Resources/<language>.lproj/Localizable.strings`. Each key is the Spanish text itself, so the
code reads like the interface. To add a language, create another `.lproj` folder with the same keys.

## 🎨 Brand

<img align="left" src="docs/logo/modelnap-mark-forest-512.png" width="84" alt="ModelNap logo">

The logo is a **model taking a nap**: a rounded frame with a closed eye and a "z" escaping through the corner. It's
an original drawing defined in [`Sources/Logo.swift`](Sources/Logo.swift), which generates the app icon, the
menu bar icon, the installer and the web assets in [`docs/logo`](docs/logo): SVG in four colors, PNG,
`favicon.ico`, `favicon.svg` and `apple-touch-icon.png`.

<br clear="left">

| Use | Color |
|---|---|
| Primary green (dark backgrounds) | `#34D399` |
| Forest green (light backgrounds) | `#047857` |
| "z" on the icon | `#A7F3D0` |
| Icon background | `#101318` |

## 🔒 Privacy

- It only connects to Ollama's local API (`127.0.0.1:11434`, or `OLLAMA_HOST` if set).
- No accounts, telemetry or analytics, and nothing is sent to the internet. The code is open, so you can check.
- It never checks for updates on its own. Only when you choose **Check for Updates…** does it download the release list (`appcast.xml`) from GitHub. Updates are verified with an EdDSA signature ([Sparkle](https://sparkle-project.org)) before anything is installed.
- The only external pages it opens are the ones you click: ollama.com/download, modelnap.com and taverassolutions.com.

## 🛠️ Development

A native app (AppKit + SwiftUI) **without an Xcode project**: it builds straight with `swiftc`.

**Requirements:** Xcode 26 with Swift 6.3 (what it's built with; older versions untested) · [uv](https://docs.astral.sh/uv/) to package the `.dmg`.

```bash
./build.sh                  # app in ./build (universal binary, ad-hoc signed)
./build.sh --install        # also copies it to ~/Applications and relaunches it
./build.sh --test           # IdleTracker tests
./docs/generate-images.sh   # regenerates this README's images and the logo
```

### Releasing a version

```bash
echo 1.4.0 > VERSION
DEVELOPER_ID="Developer ID Application: Erik Manuel Taveras Tavarez (794R79NU32)" \
NOTARY_PROFILE=taveras-notary ./package.sh
```

`package.sh` signs with the hardened runtime, **notarizes and staples** both the app and the `.dmg`, and leaves
`dist/ModelNap-<version>.dmg` with its `.sha256`. Notarization credentials live in the keychain
(`xcrun notarytool store-credentials`). Without those variables you get an ad-hoc build for local testing only.

### Command-line tools

```bash
B="/Applications/ModelNap.app/Contents/MacOS/ModelNap"
"$B" --status                 # detected mechanism and whether the API responds
"$B" --on | --off             # same path as the panel button
"$B" --memory                 # Mac memory and runner CPU time
"$B" --idle-test 20           # tests auto-free with a 20 s limit
"$B" --splash status | on [model] | off | idle-test 20
"$B" --snapshot panel.png [light|dark] [settings] [demo] [-AppleLanguages "(en)"]
```

### URL scheme

ModelNap registers the `modelnap://` scheme, so Raycast, Alfred, Shortcuts or any other tool that can
open a URL can control it without the Terminal:

```text
modelnap://on        # turn Ollama on
modelnap://off       # turn Ollama off
modelnap://free      # unload the models from memory, keeping Ollama running
modelnap://status    # open the panel with the current state
```

It uses the same path as the panel button, so Ollama is always stopped the way it was started. It works
even when ModelNap wasn't running (macOS opens the app for you), and turning Ollama on when it is
already on does nothing — a keyboard shortcut never restarts the server and drops the loaded model.
Unknown URLs are ignored.

### Project layout

```text
Sources/
├── main.swift            Startup, menu bar, context menu and command-line modes
├── Ollama.swift          Mechanism detection, on/off, Ollama API and state
├── Splash.swift          Splash: start/stop, /status, SplashActivity and state
├── Activity.swift        Runner CPU time and IdleTracker (idle detection)
├── SystemMemory.swift    Memory in use and system pressure
├── HotKey.swift          Global ⌥⌘O shortcut (Carbon, no Accessibility permission)
├── ContentView.swift     Panel, memory, models and settings
├── Theme.swift           Colors and typography
├── Logo.swift            Logo geometry (icon, menu bar, dmg and web)
├── Mark.swift            Menu bar icon, header and app icon
└── L10n.swift            Translations and language picker
Resources/                es.lproj and en.lproj
Tests/                    IdleTracker tests
Tools/                    Icon, logo, dmg background and README images
docs/logo/                Web logo assets (SVG, PNG, favicon)
packaging/                dmgbuild settings
```

## 🗺️ Roadmap

- [x] Updates with [Sparkle](https://sparkle-project.org), only when you ask for them
- [ ] Verify detection with Ollama.app
- [ ] Apple Shortcuts and Siri ("Turn off Ollama")
- [ ] Download and delete models from the panel
- [x] `modelnap://on|off` links for Raycast and Alfred
- [x] Website at [modelnap.com](https://modelnap.com) with public download
- [ ] Control Center toggle (macOS 26)

See [CHANGELOG.md](CHANGELOG.md) for the release history.

## 🤝 Contributing

Contributions are welcome. Where help matters most right now:

- 🧪 **Testing with Ollama.app** and on **Intel Macs**: open an [issue](https://github.com/eriktaveras/modelnap/issues/new/choose) and tell us how it went.
- 🌍 **Translations**: copy `Resources/en.lproj` to your language.
- 🔌 **Other engines** (LM Studio, MLX, llama.cpp): propose the approach in an issue before writing code.

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a PR. Report security issues privately
(see [SECURITY.md](SECURITY.md)).

## ❓ FAQ

<details>
<summary><b>Is it made by Ollama?</b></summary>
<br>
No. It's an independent project by Taveras Solutions, not affiliated with Ollama.
</details>

<details>
<summary><b>What happens to my apps that use Ollama while it's off?</b></summary>
<br>
They won't respond until you turn it back on. If you only want your RAM back, use <i>Free</i> or auto-free when idle: Ollama stays on and reloads the model with the next message.
</details>

<details>
<summary><b>Does Ollama start again when I restart my Mac?</b></summary>
<br>
It depends on your install. If Ollama starts with the system (Ollama.app as a login item, or <code>brew services</code>), it will start again. ModelNap doesn't change that configuration.
</details>

<details>
<summary><b>The ⌥⌘O shortcut does nothing</b></summary>
<br>
Another app may be using the same combination: macOS doesn't report conflicts between apps. Turn it off in Settings or change the other app's shortcut.
</details>

<details>
<summary><b>Can I fork it?</b></summary>
<br>
Yes, the code is MIT. If you distribute a modified build, give it a different name, logo and bundle identifier: the "ModelNap" name and logo are reserved (see <a href="TRADEMARKS.md">TRADEMARKS.md</a>).
</details>

<details>
<summary><b>Does it make models faster?</b></summary>
<br>
No. It frees memory and lets you control when Ollama is running; speed depends on the model and your Mac.
</details>

---

<div align="center">
<sub>
<a href="https://modelnap.com"><b>modelnap.com</b></a> · Made by <a href="https://taverassolutions.com"><b>Taveras Solutions</b></a> ·
Code under the <a href="LICENSE">MIT License</a> · the ModelNap name and logo are reserved (<a href="TRADEMARKS.md">TRADEMARKS.md</a>).<br>
Ollama is a trademark of its respective owners. This project is not affiliated with Ollama.
</sub>
</div>
