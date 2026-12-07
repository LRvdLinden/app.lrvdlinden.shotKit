import Foundation
import UniformTypeIdentifiers

enum PrefKey {
    static let afterOpenEditor = "capture.afterOpenEditor"
    static let afterCopy = "capture.afterCopy"
    static let afterSave = "capture.afterSave"
    static let playSound = "capture.playSound"
    static let showCursor = "capture.showCursor"
    static let delaySeconds = "capture.delaySeconds"
    static let lastRegion = "capture.lastRegion"
    static let fileFormat = "output.fileFormat"
    static let folderBookmark = "output.folderBookmark"
    static let hotKeysEnabled = "hotkeys.enabled"
    static let onboardingDone = "onboarding.done"
    static let appearance = "ui.appearance"
}

enum FileFormat: String, CaseIterable, Identifiable {
    case png, jpg
    var id: String { rawValue }
    var label: String { rawValue.uppercased() }
    var ext: String { rawValue }
    var utType: UTType { self == .png ? .png : .jpeg }
}

/// Typed access to the user's settings for code outside SwiftUI views.
enum Prefs {
    private static var d: UserDefaults { .standard }

    static func registerDefaults() {
        d.register(defaults: [
            PrefKey.afterOpenEditor: true,
            PrefKey.afterCopy: true,
            PrefKey.afterSave: false,
            PrefKey.playSound: true,
            PrefKey.showCursor: false,
            PrefKey.delaySeconds: 5,
            PrefKey.fileFormat: FileFormat.png.rawValue,
            PrefKey.hotKeysEnabled: true,
            PrefKey.appearance: AppearanceSetting.system.rawValue,
        ])
    }

    static var openEditor: Bool { d.bool(forKey: PrefKey.afterOpenEditor) }
    static var copyAfter: Bool { d.bool(forKey: PrefKey.afterCopy) }
    static var saveAfter: Bool { d.bool(forKey: PrefKey.afterSave) }
    static var playSound: Bool { d.bool(forKey: PrefKey.playSound) }
    static var showCursor: Bool { d.bool(forKey: PrefKey.showCursor) }
    static var hotKeysEnabled: Bool { d.bool(forKey: PrefKey.hotKeysEnabled) }
    static var delaySeconds: Int { max(1, min(30, d.integer(forKey: PrefKey.delaySeconds))) }
    static var fileFormat: FileFormat { FileFormat(rawValue: d.string(forKey: PrefKey.fileFormat) ?? "") ?? .png }

    /// The last selected region: display ID plus rectangle in points (display-local, top-left origin).
    static var lastRegion: (display: UInt32, rect: CGRect)? {
        get {
            guard let a = d.array(forKey: PrefKey.lastRegion) as? [Double], a.count == 5 else { return nil }
            return (UInt32(a[0]), CGRect(x: a[1], y: a[2], width: a[3], height: a[4]))
        }
        set {
            if let v = newValue {
                d.set([Double(v.display), v.rect.minX, v.rect.minY, v.rect.width, v.rect.height], forKey: PrefKey.lastRegion)
            } else {
                d.removeObject(forKey: PrefKey.lastRegion)
            }
        }
    }
}
