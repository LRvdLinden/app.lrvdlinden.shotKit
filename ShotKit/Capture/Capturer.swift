import AppKit
import ScreenCaptureKit

/// A display frozen at the moment the capture started.
struct FrozenDisplay {
    let display: SCDisplay
    let screen: NSScreen
    let image: CGImage
    /// Display bounds in global Core Graphics coordinates (top-left origin).
    let bounds: CGRect

    /// Pixels per point of the frozen image.
    var scale: CGFloat { CGFloat(image.width) / max(bounds.width, 1) }

    func crop(_ rectInPoints: CGRect) -> CGImage? {
        let r = CGRect(x: rectInPoints.minX * scale, y: rectInPoints.minY * scale,
                       width: rectInPoints.width * scale, height: rectInPoints.height * scale).integral
        return image.cropping(to: r)
    }
}

/// A capture result plus the pixel scale it was taken at.
struct Capture {
    let image: CGImage
    let scale: CGFloat
}

enum CaptureError: LocalizedError {
    case noPermission, noDisplay, failed

    var errorDescription: String? {
        switch self {
        case .noPermission: String(localized: "ShotKit needs permission to record the screen.")
        case .noDisplay: String(localized: "No screen found.")
        case .failed: String(localized: "The capture failed.")
        }
    }
}

enum Capturer {
    static var hasPermission: Bool { CGPreflightScreenCaptureAccess() }

    @discardableResult
    static func requestPermission() -> Bool { CGRequestScreenCaptureAccess() }

    static func openPermissionSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    static func shareableContent() async throws -> SCShareableContent {
        try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
    }

    static func displayID(of screen: NSScreen) -> CGDirectDisplayID? {
        (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
    }

    static func screen(for displayID: CGDirectDisplayID) -> NSScreen? {
        NSScreen.screens.first { Self.displayID(of: $0) == displayID }
    }

    /// The screen that currently holds the mouse pointer.
    static var screenUnderMouse: NSScreen? {
        let p = NSEvent.mouseLocation
        return NSScreen.screens.first { NSMouseInRect(p, $0.frame, false) } ?? NSScreen.main
    }

    static func ownApplication(in content: SCShareableContent) -> [SCRunningApplication] {
        content.applications.filter { $0.bundleIdentifier == Bundle.main.bundleIdentifier }
    }

    /// Captures a display, or a part of it (`sourceRect` in points, display-local, top-left origin).
    static func capture(display: SCDisplay, content: SCShareableContent, sourceRect: CGRect? = nil,
                        excludeOwnApp: Bool = false, showsCursor: Bool = Prefs.showCursor) async throws -> CGImage {
        let filter = excludeOwnApp
            ? SCContentFilter(display: display, excludingApplications: ownApplication(in: content), exceptingWindows: [])
            : SCContentFilter(display: display, excludingWindows: [])
        let cfg = SCStreamConfiguration()
        let scale = CGFloat(filter.pointPixelScale)
        let rect = sourceRect ?? CGRect(x: 0, y: 0, width: CGFloat(display.width), height: CGFloat(display.height))
        if let sourceRect { cfg.sourceRect = sourceRect }
        cfg.width = max(1, Int((rect.width * scale).rounded()))
        cfg.height = max(1, Int((rect.height * scale).rounded()))
        cfg.showsCursor = showsCursor
        cfg.colorSpaceName = CGColorSpace.sRGB
        return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: cfg)
    }

    /// Captures one window on its own (no overlapping windows), without its shadow.
    static func capture(window: SCWindow) async throws -> Capture {
        let filter = SCContentFilter(desktopIndependentWindow: window)
        let cfg = SCStreamConfiguration()
        let scale = CGFloat(filter.pointPixelScale)
        cfg.width = max(1, Int((filter.contentRect.width * scale).rounded()))
        cfg.height = max(1, Int((filter.contentRect.height * scale).rounded()))
        cfg.showsCursor = false
        cfg.ignoreShadowsSingleWindow = true
        cfg.colorSpaceName = CGColorSpace.sRGB
        let image = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: cfg)
        return Capture(image: image, scale: scale)
    }

    /// Freezes every display so the user can select on a still image.
    static func freezeAll(content: SCShareableContent) async throws -> [FrozenDisplay] {
        var result: [FrozenDisplay] = []
        for display in content.displays {
            guard let screen = Self.screen(for: display.displayID) else { continue }
            let image = try await capture(display: display, content: content)
            result.append(FrozenDisplay(display: display, screen: screen, image: image,
                                        bounds: CGDisplayBounds(display.displayID)))
        }
        if result.isEmpty { throw CaptureError.noDisplay }
        return result
    }

    /// On-screen windows of other apps, front to back.
    static func orderedWindows(_ content: SCShareableContent) -> [SCWindow] {
        let info = (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
            as? [[String: Any]]) ?? []
        var order: [CGWindowID: Int] = [:]
        for (i, w) in info.enumerated() {
            if let n = w[kCGWindowNumber as String] as? NSNumber { order[CGWindowID(n.uint32Value)] = i }
        }
        let ownBundle = Bundle.main.bundleIdentifier
        return content.windows
            .filter { $0.isOnScreen && $0.windowLayer == 0 && $0.frame.width > 40 && $0.frame.height > 30
                && $0.owningApplication?.bundleIdentifier != ownBundle }
            .sorted { (order[$0.windowID] ?? .max) < (order[$1.windowID] ?? .max) }
    }

    static func playShutter() {
        guard Prefs.playSound else { return }
        let path = "/System/Library/Components/CoreAudio.component/Contents/SharedSupport/SystemSounds/system/Grab.aif"
        if let sound = NSSound(contentsOfFile: path, byReference: true) {
            sound.play()
        } else {
            NSSound(named: NSSound.Name("Tink"))?.play()
        }
    }
}
