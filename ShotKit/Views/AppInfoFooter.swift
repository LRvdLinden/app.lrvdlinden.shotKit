import SwiftUI
import AppKit

/// App icon, "Version: 1.0.0 (1)" and "© <year> ShotKit", at the very bottom of the settings.
struct AppInfoFooter: View {
    private let info = Bundle.main.infoDictionary ?? [:]
    private var appName: String {
        info["CFBundleDisplayName"] as? String ?? info["CFBundleName"] as? String ?? "ShotKit"
    }
    private var version: String { info["CFBundleShortVersionString"] as? String ?? "–" }
    private var build: String { info["CFBundleVersion"] as? String ?? "–" }
    /// String(...) avoids "2.026" from number formatting.
    private var year: String { String(Calendar.current.component(.year, from: .now)) }

    var body: some View {
        VStack(spacing: 8) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
                .padding(.bottom, 4)
            Text(verbatim: "\(AppInfoText.current.version): \(version) (\(build))")
            Text(verbatim: "© \(year) \(appName)")
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .accessibilityElement(children: .combine)
    }
}

struct AppInfoText {
    let version: String
    static var current: AppInfoText { all[AppLanguage.code] ?? all["en"]! }
    static let all: [String: AppInfoText] = [
        "nl": .init(version: "Versie"), "en": .init(version: "Version"),
        "de": .init(version: "Version"), "fr": .init(version: "Version"),
        "es": .init(version: "Versión"), "it": .init(version: "Versione"),
        "sv": .init(version: "Version"), "no": .init(version: "Versjon"),
        "da": .init(version: "Version"), "pl": .init(version: "Wersja"),
    ]
}
