<p align="center">
  <img src="icon.svg" alt="DNSSwitcher logo" width="140">
</p>

<h1 align="center">DNSSwitcher</h1>

<p align="center">
   <strong>A lightweight macOS menu bar app for DNS profile switching</strong><br>
   <em>No Dock icon. It lives entirely in your menu bar.</em>
</p>

<p align="center">
  <a href="https://www.swift.org"><img alt="Swift 6" src="https://shieldcn.dev/badge/Swift-6-f05138.svg?variant=secondary&amp;logo=swift"></a>
  <a href="https://www.apple.com/macos"><img alt="macOS 13 or later" src="https://shieldcn.dev/badge/macOS-13%2B-171717.svg?variant=secondary&amp;logo=apple"></a>
  <a href="https://brew.sh"><img alt="Homebrew" src="https://shieldcn.dev/badge/Homebrew-supported-fbb040.svg?variant=secondary&amp;logo=homebrew&amp;logoColor=171717"></a>
  <a href="https://github.com/kacigaya/dns-switcher/blob/main/LICENSE"><img alt="MIT License" src="https://shieldcn.dev/github/license/kacigaya/dns-switcher.svg?variant=secondary"></a>
</p>

## Screenshots

| Dark | Light |
|---|---|
| <img src="docs/screenshots/preferences-dark.png" alt="Preferences window in dark mode" width="400"> | <img src="docs/screenshots/preferences-light.png" alt="Preferences window in light mode" width="400"> |

## Features

- Switch DNS profiles with two clicks from the menu bar
- Ships with Cloudflare, Quad9, AdGuard, Google, Cloudflare Family, Control D Ads, and DNS4EU profiles
- Create custom profiles with any DNS servers
- "Off (DHCP)" resets to automatic DNS
- Apply to all network interfaces or just the primary one
- Launch at login support
- IPv4 and IPv6 server validation
- One administrator prompt per change, no stored credentials

## Built-in DNS profiles

| Profile | Primary | Secondary |
|---|---|---|
| Cloudflare | `1.1.1.1` | `1.0.0.1` |
| Quad9 | `9.9.9.9` | `149.112.112.112` |
| AdGuard | `94.140.14.14` | `94.140.15.15` |
| Google | `8.8.8.8` | `8.8.4.4` |
| Cloudflare Family | `1.1.1.3` | `1.0.0.3` |
| Control D Ads | `76.76.2.2` | `76.76.10.2` |
| DNS4EU | `86.54.11.100` | `86.54.11.200` |

Choose Off (DHCP) to clear these and return to your network's automatic DNS.

## Installation

### Homebrew

```bash
brew tap kacigaya/tap
brew install --cask dnsswitcher
# Remove quarantine attribute to avoid Gatekeeper warnings
xattr -d com.apple.quarantine /Applications/DNSSwitcher.app
```

### Manual

1. Download the latest DMG from [Releases](https://github.com/kacigaya/dns-switcher/releases)
2. Drag DNS Switcher to Applications
3. Run `xattr -d com.apple.quarantine /Applications/DNSSwitcher.app`
4. Launch the app. A globe icon with two circular arrows appears in the menu bar.

### Build from source

```bash
git clone https://github.com/kacigaya/dns-switcher.git
cd dns-switcher
make app
open ".build/apple/Products/Release/DNSSwitcher.app"
```

## Usage

Click the globe icon in the menu bar to see your DNS profiles. Select one to apply it. Choose Off (DHCP) to reset to automatic DNS. Open Preferences to manage profiles and settings. In Preferences, double-click a profile to edit it. Right-click a profile or click its … button to edit or delete it. Press Delete to remove the selected profile.

## How it works

The app never talks to a DNS resolver itself. It shells out to macOS's own
`networksetup` tool to read and write the DNS servers of each connected network
service, then flushes the resolver cache with `dscacheutil -flushcache`.

Reading the current state spawns several `networksetup` processes, so it happens
off the main thread: the menu opens instantly from the last known state and
updates in place once the fresh read lands.

Source layout:

| Path | Contents |
|---|---|
| `Sources/DNSSwitcher/App` | App entry point, delegate, settings window |
| `Sources/DNSSwitcher/MenuBar` | Status item and menu construction |
| `Sources/DNSSwitcher/DNS` | `networksetup` wrappers, DNS state snapshot, IP parsing |
| `Sources/DNSSwitcher/Models` | `DnsProfile` and its validation rules |
| `Sources/DNSSwitcher/Storage` | `UserDefaults`-backed profile store |
| `Sources/DNSSwitcher/UI` | SwiftUI settings screen and Liquid Glass helpers |

## Development

```bash
swift test          # unit tests
make app            # build and assemble DNSSwitcher.app
make dmg            # build the distributable disk image
```

CI runs on macOS for every pull request. It builds with warnings as errors, runs
the tests, runs them again with Thread Sanitizer, and builds the app bundle.
Tests replace every privileged DNS command with a fake, so they never change the
network settings of the machine that runs them. Tagging `vX.Y.Z` runs the tests,
builds the DMG, publishes the release, and updates the Homebrew cask checksum.

## Why does it ask for my admin password?

macOS requires administrator privileges to change DNS settings via `networksetup`. The app first tries without elevation, and only when that fails does it ask, using AppleScript's `with administrator privileges`. All interfaces that need elevation are changed in a single privileged command, so you are asked at most once per switch. No credentials are stored.

## Requirements

- macOS 13.0 (Ventura) or later
- Building from source requires Xcode 26 or later on macOS 15.6 or later
