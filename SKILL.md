---
name: app-settings-guide
description: Use when building an iOS/SwiftUI app's settings, preferences, or "about" screen. Interactive workflow — asks which capabilities to include (language picker, membership, redeem code, rate, contact, privacy, etc.), collects required inputs (App Store ID, support email, legal URLs), writes a plan, then drops in SettingsKit.swift and assembles the screen.
---

# App Settings Guide

## Overview

A reusable architecture for the one screen almost every iOS app needs: settings /
preferences / about. One unified modal sheet replaces scattered menus and a
separate About page. Every row looks the same because rows are built from a
small fixed component set, not bespoke views.

Core principle: **rows are data, not layout.** A row is `(icon, tint, title,
accessory, action)`. The closed `SettingsRowAccessory` enum is the only trailing
control — that constraint is what keeps the screen consistent.

`SettingsKit.swift` (next to this file) is the self-contained, drop-in
implementation. It compiles in a blank SwiftUI iOS app (iOS 17+, Swift 6).

## When to Use

- Building a settings, preferences, or about screen for an iOS/SwiftUI app
- Adding a "rate app / contact / privacy / membership / language" section
- You want consistent rows instead of ad-hoc `HStack`s
- Skip it for: non-iOS apps; a single inline toggle (just use `Toggle`)

## Workflow

When this skill is invoked, **follow these steps in order — do not jump to
implementation.** The goal is to settle scope and inputs *before* writing code,
so the assembled screen is right the first time.

### Step 1 — Ask which capabilities to include

Use `AskUserQuestion` with `multiSelect: true`. Present the full **Capability
Catalog** below. Always-included building blocks (app badge, header, toast
scaffold) are not user-selectable — they ship with every screen.

Phrase the question to the user, e.g.:
> "新设置页要包含哪些能力？多选。" (or English equivalent)

### Step 2 — Collect required inputs

For each *selected* capability, ask only the inputs it needs (see the catalog).
Batch related questions into one `AskUserQuestion` call where possible — don't
ping the user once per field.

Defaults the user can accept verbatim:
- Languages → `System / English / 中文`
- Paywall view name → `PaywallView`
- IM platform → `WeChat`
- Test plan → Swift Testing (`@Test`)

### Step 3 — Confirm the assembled spec

Read back a one-screen summary:
- Bullet list of selected capabilities
- Resolved `AppInfo` values (App Store ID, support email, IM handle, privacy /
  terms URLs)
- Target file path for the new view (e.g., `App/Settings/SettingsView.swift`)
- Presentation entry point (which button opens the sheet)

Ask the user to **confirm or revise**. Do not proceed until they confirm.

### Step 4 — Write the plan

Write a plan file at the project's convention (`docs/plans/settings-screen.md`,
or wherever the repo already keeps planning docs — check first). The plan
includes:
- Selected capabilities and per-capability inputs from Steps 1-2
- File-by-file change list (`SettingsKit.swift` added; `SettingsView.swift`
  created; presentation wired into the existing entry point)
- TDD plan: at minimum, a snapshot or compile-time test that the screen
  presents without crashing for the default state matrix (pro / non-pro,
  permission granted / denied, etc.)

### Step 5 — Execute

1. Copy `SettingsKit.swift` from this skill's directory into the project.
2. Fill `AppInfo` with the confirmed values; delete unused fields rather than
   leaving placeholders.
3. Build `SettingsView` (or whatever the project's screen file is named) using
   the **Row patterns** below, one `SettingsSection` per capability group.
4. Wire the presentation point — usually a gear/cog button that toggles a
   `@State var showSettings = false` and presents `.sheet(isPresented:)`.
5. Adapt the marked spots to the app's design system (see *Adapting* below).
6. Run the build; manually open the sheet in the simulator to verify each
   capability works end-to-end before reporting done.

## Capability Catalog

Always included (not user-selectable):
- **App badge** — logo + display name + version
- **Header** — title + Done dismiss
- **Toast scaffold** — `.settingsToast($toast)` on the screen root

User-selectable capabilities:

| Capability | Required input(s) | Row pattern |
|------------|-------------------|-------------|
| Language picker | List of supported languages (defaults to `System / English / 中文`) | Menu + Picker over enum with `displayName` |
| Theme picker | Supported themes (defaults to `System / Light / Dark`) | Menu + Picker over enum |
| Notifications toggle | None (binds to `@State` or app-level setting) | `accessory: .check(Bool)` |
| Permission entry | Which permission(s): mic / camera / photo library | `accessory: .value(authorized ? "Enabled" : "Disabled")`, action opens `UIApplication.openSettingsURLString` |
| Multi-select preference list | Data source enum + persistence target | One row per case with `accessory: .check(set.contains(case))` |
| Membership / paywall row | Name of the paywall View; source of `isPro` state | `accessory: isPro ? .value("Active") : .chevron`, action presents paywall |
| Redeem code | None | `SKPaymentQueue.default().presentCodeRedemptionSheet()` |
| Restore purchases | None | StoreKit 2 `AppStore.sync()`, toasts result |
| Rate the app | App Store ID (or skip → falls back to `requestReview`) | Opens `apps.apple.com/.../action=write-review` |
| Contact developer | Support email | Opens `mailto:` with subject prefilled |
| Join community | IM platform (WeChat / Telegram / Discord) + handle | Copies handle to pasteboard, toasts confirmation |
| Privacy policy link | URL | `openURL` |
| Terms of use link | URL | `openURL` |

If a needed capability is not in this catalog, ask first — adding a new
capability is preferable to bypassing the row architecture.

## Architecture

```
SettingsScreen (.sheet)
├── header            fixed: title + "Done" dismiss button
├── ScrollView
│   ├── appBadge      logo image + name + version
│   └── SettingsSection ×N
│       └── GlassCard → VStack(spacing:0) of SettingsRow + SettingsRowDivider
└── .settingsToast($toast)   bottom auto-dismissing banner, layered on the root
```

Components (all in `SettingsKit.swift`):

| Component | Role |
|-----------|------|
| `AppInfo` | enum of static metadata: version, contact email, App Store id, legal URLs. The screen reads it read-only. |
| `SettingsRowAccessory` | closed enum: `.none` / `.chevron` / `.value(String)` / `.check(Bool)` |
| `SettingsRowContent` | the visual row body — reuse it as a `Menu`/`Picker` label |
| `SettingsRow` | a tappable `Button`-wrapped row |
| `SettingsSection` | section header + `GlassCard` group |
| `GlassCard` | rounded translucent container for one section |
| `SettingsRowDivider` | inset hairline between rows |
| `.settingsToast($msg)` | bottom toast, auto-dismisses 2s after `msg` goes non-nil |

## Row patterns

All demonstrated in `SettingsKit.swift`'s `SettingsScreen`:

- **Navigation** → `accessory: .chevron`, action pushes/opens.
- **Toggle / selection** → `accessory: .check(Bool)`, action flips state.
  `.check` is intentionally the *only* on/off and selected-item style — it
  doubles as a switch and a checkmark so the screen stays uniform. There is no
  `Toggle` row.
- **Read-only value** → `accessory: .value("1.2.0")`, empty action `{}`.
- **Picker / menu** → a `Menu` whose label is `SettingsRowContent` *directly*
  (not `SettingsRow` — that nests a Button in the Menu's button). Show the
  current choice with `accessory: .value(currentChoice)`. See
  `localizationSection`.
- **State-driven accessory** → the same `SettingsRow` swaps `accessory` based
  on app state (`isPro ? .value("Active") : .chevron`). Don't render two rows
  that toggle visibility — render one row whose accessory reflects state. See
  `membershipSection`.
- **Paywall entry** → a single chevron row on `Plan` opens the paywall sheet.
  The settings screen is the one place users go to check or upgrade — don't
  scatter "Upgrade" buttons elsewhere.
- **Redeem code** → one-tap `SettingsRow` calling
  `SKPaymentQueue.default().presentCodeRedemptionSheet()`. StoreKit owns the
  UI; the transaction listener grants the entitlement on success. Use this
  same row for both promo codes (non-consumables) and subscription offer
  codes.
- **Permission entry** → `accessory: .value(authorized ? "Enabled" :
  "Disabled")`, action opens `UIApplication.openSettingsURLString`. Re-read
  the authorization in `.onChange(of: scenePhase)` so the row reflects reality
  after the user returns from system Settings.
- **Copy-to-clipboard** → action sets `UIPasteboard.general.string` then sets
  `toast`. New values to copy go in `AppInfo` as a `static let`. See
  `joinGroup`.

## Adapting to a Design System

`SettingsKit.swift` uses stock SwiftUI so it compiles anywhere. Swap, in order:

- `.accentColor` / `.orange` / `.blue` → the app's color tokens
- `.font(.body)` / `.font(.caption)` → the app's font tokens
- `.ultraThinMaterial` + `.separator` in `GlassCard` → the app's card style
- Literal strings → the app's localization (`L10n.string(...)` or
  `LocalizedStringKey`)
- Hardcoded paddings (`16`, `24`, …) → spacing tokens

The component *boundaries* stay the same; only the styling primitives change.

## Common Mistakes

- **Skipping the workflow.** Jumping straight to "drop in SettingsKit.swift"
  without Steps 1-3. The catalog exists so the screen ships complete the first
  time — guessing capabilities means rework.
- **Free-form trailing views.** Adding a custom view per row instead of
  extending `SettingsRowAccessory`. If a new trailing control is needed, add
  an enum case — don't bypass it. The enum is the consistency guarantee.
- **Wrapping a `Menu` label in `SettingsRow`.** That nests a `Button` in a
  `Button`. Use `SettingsRowContent` directly as the `Menu`/`Picker` label.
- **Two rows for one state.** Rendering both an "Upgrade" row and a "Manage
  subscription" row that toggle visibility on `isPro`. Use one row with a
  state-driven accessory.
- **One toast per section.** The toast is a single modifier on the screen
  root, driven by one `@State String?`. Don't add per-row banners.
- **Forgetting `.task(id:)` on the toast.** Keying the timer on the message
  text is what restarts the 2s countdown when a second toast replaces the
  first.
- **Hidden rows that reserve space.** Rows that depend on optional data
  (privacy URL, IM handle) should be wrapped in `if let` / `if !empty` so they
  vanish entirely, not render disabled.
- **Scattering metadata.** App version, emails, and URLs belong only in
  `AppInfo`.
- **Scattering paywall entry points.** The settings membership row is the
  canonical upgrade entry. Other "Upgrade" buttons in the app should route
  here, not present their own paywall sheets in parallel.
