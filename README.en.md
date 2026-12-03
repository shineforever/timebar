<img src="docs/timebar-logo.png" alt="Time Bar Logo" width="128" align="right">

# Time Bar

[简体中文](README.md) | **English**

A macOS **Dynamic Island (Notch)** and menu bar world clock + running apps switcher, letting you glance at global times, live weather, sunrise/sunset countdowns, and switch between open Mac apps without leaving your active window.

> Built upon the open-source project **[mxshell/BetterWorldClock](https://github.com/mxshell/BetterWorldClock)** (MIT License), reimagined from a desktop widget into a hardware-merged MacBook Dynamic Island with a live running-apps dock and bilingual (Simplified Chinese / English) UI.

<p align="center">
  <img src="docs/preview-timebar.png" alt="Time Bar Dynamic Island Collapsed and Expanded Preview" width="520">
</p>

## Features

- **MacBook Dynamic Island (Notch)**
  - **Collapsed State**: Seamlessly merges into the MacBook hardware notch (or sits centered at the top on non-notch displays), displaying key cities, day/night icons, and active app indicator dots.
  - **Hover to Expand**: Smoothly unfurls when your cursor hovers over the notch, with a **Pin** button in the top-right corner to keep it open.
- **Running Apps Bar**
  - Displays real-time icons for all open GUI applications on your Mac, with an emerald indicator dot under the currently active app.
  - **Click any icon to switch directly to that app**, with horizontal scrolling and a `>` chevron button to page through more apps.
- **World Clock Cards (2–10 Cities)**
  - Sorted west to east by UTC offset, with a rotated vertical UTC label on the left edge (automatically adds a `UTC` row when no city is on UTC+0).
  - Independent dark day/night rounded cards; highlights your local city with an emerald dot and `Local` badge, plus a `DST` badge during daylight saving time.
  - **Live Weather & Sunrise/Sunset Countdowns**: Current weather icon, temperature (`°C` / `°F`), and exact countdown to the next sunrise (`↑`) or sunset (`↓`).
  - **Quick Controls**: One-click `24H / 12H` and `°C / °F` pill toggles in the footer, plus Refresh, Pin, and Settings buttons in the header.
- **Menu Bar Fallback & Bilingual UI**
  - Keeps the dotted globe icon in the menu bar for instant access and right-click quick actions.
  - Native **Simplified Chinese / English** UI: follows macOS system language by default, or switch live anytime in Settings or the right-click menu without restarting.

## Requirements

- **macOS 26** or later (Universal binary for Apple Silicon & Intel)

## Installation

### 1. Download DMG from GitHub Actions / Releases
1. Download the latest `TimeBar-….dmg` from [Releases](https://github.com/shineforever/timebar/releases) or [GitHub Actions](https://github.com/shineforever/timebar/actions).
2. Open the disk image and drag **Time Bar** into **Applications**.
3. Launch **Time Bar** from Applications (if macOS shows an unnotarized warning on first launch, go to **System Settings › Privacy & Security › Open Anyway**).

### 2. Build from Source
```bash
./build.sh            # builds build/Time Bar.app
./build.sh --install  # builds, installs to /Applications, and launches
./build.sh --test     # runs unit tests
```

Every push to `main` triggers GitHub Actions ([release.yml](.github/workflows/release.yml)) to run unit tests, build a universal binary, and upload a fresh `.dmg` artifact (and publish a GitHub Release when the version in `Resources/Info.plist` is bumped).

## Privacy

Time Bar has no accounts, analytics, or tracking. Your cities and preferences stay locally on your Mac. Network requests are only made to:

- [Open-Meteo](https://open-meteo.com) Forecast API (~every 2 hours) for city weather;
- Open-Meteo Geocoding API when searching for cities in Settings;
- Sunrise and sunset times are calculated locally on your Mac.

## Credits & License

- **Upstream Open-Source Project**: [mxshell/BetterWorldClock](https://github.com/mxshell/BetterWorldClock) (MIT License, Copyright (c) 2026 Mark Huang)
- **Weather Data**: [Open-Meteo.com](https://open-meteo.com/), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- **License**: MIT License. See [LICENSE](LICENSE).
