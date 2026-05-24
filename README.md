# app-settings-guide

[English](README.md) · [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Swift 6](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![iOS 17+](https://img.shields.io/badge/iOS-17%2B-blue.svg)](https://developer.apple.com/ios/)
[![Claude Code Skill](https://img.shields.io/badge/Claude_Code-Skill-8A63D2.svg)](https://docs.claude.com/en/docs/claude-code)

> Interactive [Claude Code](https://docs.claude.com/en/docs/claude-code) skill for building **iOS SwiftUI settings / preferences / about** screens. Asks which capabilities you want, collects the inputs (App Store ID, support email, legal URLs…), writes a plan, then drops in a self-contained `SettingsKit.swift` and assembles the screen.

<p align="center">
  <img src="screenshot.png" alt="SettingsScreen running in iPhone Simulator" width="360">
</p>

## What you get

One unified modal sheet that replaces scattered menus and a separate About page. Every row looks the same because rows are built from a small fixed component set, not bespoke views.

Core principle: **rows are data, not layout.** A row is `(icon, tint, title, accessory, action)`. The closed `SettingsRowAccessory` enum (`.none` / `.chevron` / `.value(String)` / `.check(Bool)`) is the only trailing control — that constraint is what keeps the screen consistent.

`SettingsKit.swift` is the self-contained, drop-in implementation. It compiles in a blank SwiftUI iOS app (iOS 17+, Swift 6) using only stock SwiftUI primitives.

## Install

Clone into your Claude Code skills directory:

```bash
git clone https://github.com/atian8179/app-settings-guide ~/.claude/skills/app-settings-guide
```

Restart Claude Code. The skill is now discoverable.

## Use

In any iOS / SwiftUI project, ask Claude Code to build a settings screen:

```
做一个设置页 / 加个 about 页
build a settings screen
add a preferences sheet
```

The skill takes over and runs a 5-step workflow:

1. **Capability selection** — multi-select from the catalog (language picker, membership row, redeem code, permission entry, rate, contact, privacy, terms, …)
2. **Input collection** — only what your selected capabilities need (App Store ID, support email, IM handle, legal URLs)
3. **Confirm** — read back the assembled spec for your approval
4. **Plan** — write a planning doc in your project
5. **Execute** — drop `SettingsKit.swift` into the project, fill `AppInfo`, build the `SettingsView` with the chosen sections, wire up the presentation entry point

## Capability catalog

| Capability | Required input |
|------------|----------------|
| Language picker | Supported languages (defaults `System / English / 中文`) |
| Theme picker | Supported themes (defaults `System / Light / Dark`) |
| Notifications toggle | None |
| Permission entry | Which permission(s): mic / camera / photo library |
| Multi-select preference list | Data source enum + persistence target |
| Membership / paywall row | Paywall View name; source of `isPro` state |
| Redeem code | None (uses StoreKit's system sheet) |
| Restore purchases | None |
| Rate the app | App Store ID (or skip → falls back to `requestReview`) |
| Contact developer | Support email |
| Join community | IM platform + handle (copy-to-clipboard + toast) |
| Privacy policy link | URL |
| Terms of use link | URL |

Always included (not selectable): app badge (logo + name + version), header with Done dismiss, toast scaffold.

## Use it manually, without Claude Code

If you just want the source: copy `SettingsKit.swift` directly into your project, fill `AppInfo`, and assemble your screen from the components. The file is ~410 lines and has no external dependencies beyond `SwiftUI` / `StoreKit` / `UIKit`.

See [SKILL.md](SKILL.md) for full architecture, row patterns, and common-mistake notes.

## Adapting to your design system

`SettingsKit.swift` uses stock SwiftUI primitives so it compiles anywhere. Swap, in order:

- `.accentColor` / `.orange` / `.blue` → your color tokens
- `.font(.body)` / `.font(.caption)` → your font tokens
- `.ultraThinMaterial` + `.separator` in `GlassCard` → your card style
- Literal strings → your localization layer
- Hardcoded paddings → your spacing tokens

The component *boundaries* stay the same; only the styling primitives change.

## Requirements

- iOS 17+
- Swift 6
- Xcode 16+

## License

[MIT](LICENSE)
