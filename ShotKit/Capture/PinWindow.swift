import AppKit

/// A screenshot that floats above other windows. Drag to move, scroll to resize,
/// ⌥ + scroll for transparency, double-click to edit, Esc to close.
@MainActor
enum PinController {
    private static var panels: [PinPanel] = []

    /// `screenRect` in AppKit screen coordinates; when nil the pin is centred on the main screen.
    static func pin(_ capture: Capture, screenRect: CGRect? = nil) {
        let pointSize = CGSize(width: CGFloat(capture.image.width) / capture.scale,
                               height: CGFloat(capture.image.height) / capture.scale)
        var frame = screenRect ?? {
            let vf = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
            var size = pointSize
            let fit = min(1, vf.width * 0.6 / size.width, vf.height * 0.6 / size.height)
            size = CGSize(width: size.width * fit, height: size.height * fit)
            return CGRect(x: vf.midX - size.width / 2, y: vf.midY - size.height / 2, width: size.width, height: size.height)
        }()
        frame.size.width = max(frame.width, 24)
        frame.size.height = max(frame.height, 24)
        let panel = PinPanel(capture: capture, frame: frame)
        panel.onClose = { p in
            panels.removeAll { $0 === p }
            AppController.shared.pinCount = panels.count
        }
        panels.append(panel)
        AppController.shared.pinCount = panels.count
        panel.orderFrontRegardless()
        panel.makeKey()
    }

    static func closeAll() {
        for p in panels { p.close() }
        panels.removeAll()
        AppController.shared.pinCount = 0
    }

    static var count: Int { panels.count }
}

final class PinPanel: NSPanel {
    let capture: Capture
    var onClose: ((PinPanel) -> Void)?

    init(capture: Capture, frame: CGRect) {
        self.capture = capture
        super.init(contentRect: frame, styleMask: [.borderless, .resizable, .nonactivatingPanel], backing: .buffered, defer: false)
        level = .floating
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isMovableByWindowBackground = true
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        aspectRatio = frame.size
        let view = PinView(frame: CGRect(origin: .zero, size: frame.size))
        view.image = NSImage(cgImage: capture.image, size: frame.size)
        view.autoresizingMask = [.width, .height]
        contentView = view
    }

    override var canBecomeKey: Bool { true }

    override func close() {
        super.close()
        onClose?(self)
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { close() } else { super.keyDown(with: event) }
    }

    override func scrollWheel(with event: NSEvent) {
        let delta = event.scrollingDeltaY * (event.hasPreciseScrollingDeltas ? 0.004 : 0.04)
        if event.modifierFlags.contains(.option) {
            alphaValue = min(1, max(0.2, alphaValue + delta))
            return
        }
        let factor = 1 + delta
        var f = frame
        let newSize = CGSize(width: max(40, f.width * factor), height: max(40, f.height * factor))
        f.origin.x -= (newSize.width - f.width) / 2
        f.origin.y -= (newSize.height - f.height) / 2
        f.size = newSize
        setFrame(f, display: true)
    }

    @objc func copyImage(_ sender: Any?) {
        FileStore.copy(capture.image)
        Toast.shared.show(String(localized: "Copied to clipboard"))
    }

    @objc func saveImage(_ sender: Any?) {
        if let url = try? FileStore.save(capture.image) {
            Toast.shared.show(String(localized: "Saved as") + " " + url.lastPathComponent)
        }
    }

    @objc func editImage(_ sender: Any?) {
        EditorWindowController.open(capture)
        close()
    }

    @objc func actualSize(_ sender: Any?) {
        let size = CGSize(width: CGFloat(capture.image.width) / capture.scale, height: CGFloat(capture.image.height) / capture.scale)
        setFrame(CGRect(origin: frame.origin, size: size), display: true)
        alphaValue = 1
    }

    @objc func closePin(_ sender: Any?) { close() }
}

final class PinView: NSImageView {
    override init(frame: NSRect) {
        super.init(frame: frame)
        imageScaling = .scaleAxesIndependently
        wantsLayer = true
        layer?.cornerRadius = 6
        layer?.masksToBounds = true
        layer?.borderWidth = 1
        layer?.borderColor = NSColor.black.withAlphaComponent(0.15).cgColor
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override var mouseDownCanMoveWindow: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2, let panel = window as? PinPanel {
            panel.editImage(nil)
            return
        }
        window?.performDrag(with: event)
    }

    override func menu(for event: NSEvent) -> NSMenu? {
        guard let panel = window as? PinPanel else { return nil }
        let menu = NSMenu()
        func add(_ title: String, _ action: Selector, _ key: String = "") {
            let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
            item.target = panel
            menu.addItem(item)
        }
        add(String(localized: "Copy"), #selector(PinPanel.copyImage(_:)))
        add(String(localized: "Save"), #selector(PinPanel.saveImage(_:)))
        add(String(localized: "Open in editor"), #selector(PinPanel.editImage(_:)))
        add(String(localized: "Actual size"), #selector(PinPanel.actualSize(_:)))
        menu.addItem(.separator())
        add(String(localized: "Close"), #selector(PinPanel.closePin(_:)))
        return menu
    }
}
