// SettingsKit — a self-contained, drop-in settings/about screen for SwiftUI iOS apps.
//
// Paste this file into a new app and it compiles as-is (iOS 17+, Swift 6) using
// only stock SwiftUI primitives. Then swap the marked spots for your own design
// system: `.accentColor` → your accent token, `.font(.body)` → your font tokens,
// and the literal strings → your localization layer.
//
// What you get:
//   AppInfo               — one place for version + contact + legal URLs
//   SettingsRowAccessory  — trailing control: chevron / value / toggle-check
//   SettingsRowContent    — the visual row body (reuse as a Menu/Picker label)
//   SettingsRow           — a tappable row (Button-wrapped content)
//   SettingsSection       — section header + grouped card of rows
//   GlassCard             — the rounded translucent container for a section
//   .settingsToast($msg)  — bottom toast that auto-dismisses after 2s
//   SettingsScreen        — a worked example assembling all of the above

import StoreKit
import SwiftUI
import UIKit

// MARK: - App metadata

/// Static app identity + developer contact channels. Centralised so the App
/// Store ID and legal URLs have exactly one place to be filled in once
/// registration is done. The screen reads these read-only.
enum AppInfo {
    static let displayName = "My App"

    /// Support inbox shown behind "Contact developer".
    static let supportEmail = "you@example.com"

    /// Developer IM handle. Copied to the clipboard from a "join group" row.
    static let developerWechat = ""

    /// Numeric App Store id, e.g. "6480000000". Empty until the app is
    /// registered — the rating action then falls back to in-app `requestReview`.
    static let appStoreID = ""

    /// Public privacy-policy / terms URL. The row hides itself while empty.
    static let privacyPolicyURL = ""

    static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }

    /// Deep link straight to the App Store "write a review" sheet.
    static var writeReviewURL: URL? {
        guard !appStoreID.isEmpty else { return nil }
        return URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review")
    }

    static var privacyURL: URL? {
        privacyPolicyURL.isEmpty ? nil : URL(string: privacyPolicyURL)
    }

    static var supportMailURL: URL? {
        let subject = "\(displayName) feedback"
        let encoded = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? subject
        return URL(string: "mailto:\(supportEmail)?subject=\(encoded)")
    }
}

// MARK: - Row accessory

/// Trailing accessory shown at the end of a settings row. A closed enum keeps
/// every row visually consistent — there is no free-form trailing view.
enum SettingsRowAccessory {
    case none
    case chevron
    case value(String)
    case check(Bool)
}

// MARK: - Row content (the visual body)

/// The visual body of one row: a leading tinted icon, a title, and a trailing
/// accessory. Kept separate from `SettingsRow` so it can be reused as the label
/// of a `Menu` or `Picker`, where wrapping it in another `Button` is redundant.
struct SettingsRowContent: View {
    var systemImage: String? = nil
    var tint: Color = .accentColor          // ← swap for your accent token
    let title: String
    var accessory: SettingsRowAccessory = .chevron

    var body: some View {
        HStack(spacing: 12) {
            if let systemImage {
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.16))
                        .frame(width: 32, height: 32)
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(tint)
                }
            }
            Text(title)
                .font(.body.weight(.medium))    // ← swap for your font token
                .foregroundStyle(.primary)
            Spacer()
            accessoryView
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())              // whole row is the tap target
    }

    @ViewBuilder
    private var accessoryView: some View {
        switch accessory {
        case .none:
            EmptyView()
        case .chevron:
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.tertiary)
        case let .value(text):
            Text(text)
                .font(.body)
                .foregroundStyle(.secondary)
        case let .check(on):
            Image(systemName: on ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(on ? AnyShapeStyle(tint) : AnyShapeStyle(.tertiary))
        }
    }
}

// MARK: - Tappable row

/// One tappable row. For non-tappable labels (a `Menu`/`Picker` label) use
/// `SettingsRowContent` directly instead.
struct SettingsRow: View {
    var systemImage: String? = nil
    var tint: Color = .accentColor
    let title: String
    var accessory: SettingsRowAccessory = .chevron
    var enabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsRowContent(
                systemImage: systemImage,
                tint: tint,
                title: title,
                accessory: accessory
            )
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.55)
    }
}

// MARK: - Section building blocks

/// Small uppercase-ish caption shown above each grouped card.
struct SettingsSectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 4)
    }
}

/// The rounded translucent container that holds a section's rows.
struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.separator, lineWidth: 0.5)
            }
    }
}

/// A complete section: a header above a card. Pass the rows as the content;
/// `rowDivider` separates them inside a `VStack(spacing: 0)`.
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 8) {
            SettingsSectionHeader(title: title)
            GlassCard { VStack(spacing: 0) { content } }
        }
    }
}

/// Hairline divider between rows in a card. Inset to clear the leading icon.
struct SettingsRowDivider: View {
    var body: some View {
        Rectangle()
            .fill(.separator)
            .frame(height: 0.5)
            .padding(.leading, 60)
    }
}

// MARK: - Toast

/// Bottom toast that auto-dismisses 2s after `message` becomes non-nil.
/// Attach once to the screen root: `.settingsToast($toast)`.
extension View {
    func settingsToast(_ message: Binding<String?>) -> some View {
        modifier(SettingsToastModifier(message: message))
    }
}

private struct SettingsToastModifier: ViewModifier {
    @Binding var message: String?

    func body(content: Content) -> some View {
        ZStack(alignment: .bottom) {
            content
            if let text = message {
                Text(text)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .background(
                        Capsule(style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay { Capsule(style: .continuous).stroke(.separator, lineWidth: 0.5) }
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    // `id:` restarts the timer when a new message replaces an old one.
                    .task(id: text) {
                        try? await Task.sleep(for: .seconds(2))
                        withAnimation(.smooth(duration: 0.25)) { message = nil }
                    }
            }
        }
    }
}

// MARK: - Worked example: a full settings screen

/// App-wide language choice — the model behind the language picker row.
/// Real apps usually back this with an `@Observable` LocaleManager that the
/// row binds to via `@Bindable`; the example uses a local `@State` to keep
/// `SettingsKit.swift` self-contained.
private enum AppLanguage: String, CaseIterable, Identifiable {
    case system, english, chinese
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .system:  "System"
        case .english: "English"
        case .chinese: "中文"
        }
    }
}

/// Presented as a `.sheet`. Layout shell: a fixed header over a `ScrollView`
/// of an app badge + grouped sections, with a toast layered on the root.
struct SettingsScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    @State private var notificationsOn = true
    @State private var language: AppLanguage = .system
    @State private var isPro = false
    @State private var toast: String?

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 20) {
                    appBadge
                    preferencesSection
                    localizationSection
                    membershipSection
                    aboutSection
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 24)
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .settingsToast($toast)          // toast layered above everything
    }

    private var header: some View {
        HStack {
            Text("Settings")
                .font(.title2.weight(.bold))
            Spacer()
            Button("Done") { dismiss() }
                .font(.body.weight(.semibold))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
    }

    private var appBadge: some View {
        VStack(spacing: 12) {
            // Add an "AppLogo" imageset to Assets.xcassets. A missing asset
            // renders blank (with a console warning) — it is NOT a graceful
            // fallback, so ship the asset before relying on this badge.
            Image("AppLogo")
                .resizable()
                .scaledToFill()
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(.separator, lineWidth: 0.5)
                }
            Text(AppInfo.displayName)
                .font(.title3.weight(.semibold))
            Text("Version \(AppInfo.version)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var preferencesSection: some View {
        SettingsSection(title: "Preferences") {
            // A toggle row modelled with `.check` — tap flips local state.
            SettingsRow(
                systemImage: "bell.fill",
                tint: .orange,
                title: "Notifications",
                accessory: .check(notificationsOn)
            ) {
                notificationsOn.toggle()
            }
        }
    }

    // A picker row. The `Menu` label is `SettingsRowContent` *directly* — never
    // `SettingsRow`, which would nest a Button inside the Menu's own button.
    // The current selection shows through `accessory: .value(...)`.
    //
    // In a real app the selection is usually bound to an `@Observable`
    // LocaleManager via `@Bindable var manager = localeManager`, so changing
    // the picker immediately re-renders the whole app's localized strings.
    private var localizationSection: some View {
        SettingsSection(title: "Language") {
            Menu {
                Picker("Language", selection: $language) {
                    ForEach(AppLanguage.allCases) { Text($0.displayName).tag($0) }
                }
            } label: {
                SettingsRowContent(
                    systemImage: "globe",
                    tint: .blue,
                    title: "Language",
                    accessory: .value(language.displayName)
                )
            }
            .buttonStyle(.plain)
        }
    }

    // Membership entry. The crown row's accessory swaps with entitlement
    // state: `.value("Active")` when subscribed (read-only label), `.chevron`
    // when not (tap opens the paywall). Don't render two separate rows that
    // toggle visibility — one row whose accessory reflects state is the
    // pattern.
    //
    // The redeem row delegates to StoreKit's system sheet — one tap, no UI
    // of our own. Use the same entry point for both promo codes (non-
    // consumables) and subscription offer codes; the app's transaction
    // listener grants the entitlement when redemption succeeds.
    private var membershipSection: some View {
        SettingsSection(title: "Membership") {
            SettingsRow(
                systemImage: "crown.fill",
                tint: .orange,
                title: "Plan",
                accessory: isPro ? .value("Active") : .chevron
            ) {
                if !isPro { openPaywall() }
            }
            SettingsRowDivider()
            SettingsRow(
                systemImage: "gift.fill",
                tint: .blue,
                title: "Redeem code",
                action: redeemCode
            )
        }
    }

    private var aboutSection: some View {
        SettingsSection(title: "About") {
            SettingsRow(systemImage: "star.fill", tint: .yellow, title: "Rate the app", action: rateApp)
            SettingsRowDivider()
            SettingsRow(systemImage: "envelope.fill", tint: .blue, title: "Contact developer", action: contactDeveloper)
            if !AppInfo.developerWechat.isEmpty {
                SettingsRowDivider()
                SettingsRow(
                    systemImage: "bubble.left.and.bubble.right.fill",
                    tint: .green,
                    title: "Join the user group",
                    accessory: .value(AppInfo.developerWechat),
                    action: joinGroup
                )
            }
            if let privacy = AppInfo.privacyURL {
                SettingsRowDivider()
                SettingsRow(systemImage: "lock.fill", tint: .green, title: "Privacy policy") {
                    openURL(privacy)
                }
            }
        }
    }

    // MARK: Actions

    private func rateApp() {
        if let url = AppInfo.writeReviewURL {
            openURL(url)
        } else {
            requestReview()        // fallback while the app has no App Store id
        }
    }

    private func contactDeveloper() {
        guard let mail = AppInfo.supportMailURL else { return }
        openURL(mail)
    }

    private func joinGroup() {
        UIPasteboard.general.string = AppInfo.developerWechat
        withAnimation(.smooth(duration: 0.25)) {
            toast = "ID copied — add the developer to join"
        }
    }

    private func openPaywall() {
        // Replace with `.sheet(isPresented:)` presenting the app's paywall view.
        // The example just toasts so SettingsKit.swift stays self-contained.
        withAnimation(.smooth(duration: 0.25)) {
            toast = "Open paywall…"
        }
    }

    private func redeemCode() {
        // Generic redemption sheet — handles both non-consumable promo codes
        // and subscription offer codes. The app's `Transaction.updates`
        // listener (in MembershipStore or equivalent) grants the entitlement
        // when redemption succeeds.
        SKPaymentQueue.default().presentCodeRedemptionSheet()
    }
}
