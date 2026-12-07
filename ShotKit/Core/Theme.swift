import SwiftUI
import AppKit

extension Color {
    /// A colour with a separate dark-mode value (hex 0xRRGGBB).
    init(light: UInt32, dark: UInt32) {
        func rgb(_ hex: UInt32) -> (CGFloat, CGFloat, CGFloat) {
            (CGFloat((hex >> 16) & 0xFF) / 255, CGFloat((hex >> 8) & 0xFF) / 255, CGFloat(hex & 0xFF) / 255)
        }
        let (lr, lg, lb) = rgb(light), (dr, dg, db) = rgb(dark)
        self.init(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor(srgbRed: dr, green: dg, blue: db, alpha: 1)
                : NSColor(srgbRed: lr, green: lg, blue: lb, alpha: 1)
        })
    }
}

enum Theme {
    static let accent = Color(light: 0x2747E8, dark: 0x8A9DFF)
    static let ink = Color(light: 0x121726, dark: 0xE9ECF4)
    static let muted = Color(light: 0x5D6578, dark: 0x98A0B3)
    static let logoTile = Color(red: 0x12 / 255, green: 0x17 / 255, blue: 0x26 / 255)
    static let logoDot = Color(red: 0x4C / 255, green: 0x6B / 255, blue: 0xFF / 255)
}

/// Automatic / Light / Dark. Applied to the whole app through NSApp.appearance.
enum AppearanceSetting: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: LocalizedStringKey {
        switch self {
        case .system: "Automatic"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
    var nsAppearance: NSAppearance? {
        switch self {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }

    static var current: AppearanceSetting {
        AppearanceSetting(rawValue: UserDefaults.standard.string(forKey: PrefKey.appearance) ?? "") ?? .system
    }

    static func apply() {
        NSApp.appearance = current.nsAppearance
    }
}

/// The app language (first two letters), with Norwegian Bokmål mapped to "no".
enum AppLanguage {
    static var code: String {
        let raw = (Bundle.main.preferredLocalizations.first ?? "en").lowercased()
        let lang = String(raw.prefix(2))
        return (lang == "nb" || lang == "nn") ? "no" : lang
    }
}
