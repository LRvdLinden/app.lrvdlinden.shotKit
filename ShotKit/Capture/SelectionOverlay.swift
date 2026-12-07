import AppKit
import ScreenCaptureKit

enum SelectionMode {
    /// Drag an area; a click without dragging takes the window under the pointer as the area.
    case region
    /// Click a window to capture it on its own.
    case window
}

enum SelectionResult {
    case region(FrozenDisplay, CGRect)
    case window(SCWindow)
    case cancelled
}

/// Full-screen overlay on every display, drawn over the frozen screen image.
@MainActor
final class SelectionOverlay {
    private var windows: [OverlayWindow] = []
    private var continuation: CheckedContinuation<SelectionResult, Never>?

    func run(frozen: [FrozenDisplay], windows scWindows: [SCWindow], mode: SelectionMode, hint: String) async -> SelectionResult {
        await withCheckedContinuation { cont in
            continuation = cont
            for f in frozen {
                let win = OverlayWindow(screen: f.screen)
                let local = scWindows.compactMap { w -> (SCWindow, CGRect)? in
                    let r = w.frame.intersection(f.bounds)
                    guard !r.isNull, r.width > 20, r.height > 20 else { return nil }
                    return (w, r.offsetBy(dx: -f.bounds.minX, dy: -f.bounds.minY))
                }
                let view = SelectionView(frozen: f, windows: local, mode: mode, hint: hint)
                view.onFinish = { [weak self] result in self?.finish(result) }
                win.contentView = view
                windows.append(win)
                win.makeKeyAndOrderFront(nil)
                win.makeFirstResponder(view)
            }
            NSApp.activate(ignoringOtherApps: true)
            // Give keyboard focus to the overlay under the mouse.
            if let screen = Capturer.screenUnderMouse,
               let win = windows.first(where: { $0.screen == screen }) {
                win.makeKeyAndOrderFront(nil)
            }
        }
    }

    private func finish(_ result: SelectionResult) {
        guard let cont = continuation else { return }
        continuation = nil
        for w in windows { w.orderOut(nil) }
        windows.removeAll()
        cont.resume(returning: result)
    }
}

final class OverlayWindow: NSWindow {
    init(screen: NSScreen) {
        super.init(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        setFrame(screen.frame, display: false)
        level = .screenSaver
        isOpaque = true
        backgroundColor = .black
        hasShadow = false
        isReleasedWhenClosed = false
        acceptsMouseMovedEvents = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class SelectionView: NSView {
    var onFinish: ((SelectionResult) -> Void)?

    private let frozen: FrozenDisplay
    private let nsImage: NSImage
    private let windows: [(SCWindow, CGRect)]
    private var mode: SelectionMode
    private let hint: String

    private var dragStart: CGPoint?
    private var selection: CGRect?
    private var mouse: CGPoint?
    private var hovered: (SCWindow, CGRect)?

    init(frozen: FrozenDisplay, windows: [(SCWindow, CGRect)], mode: SelectionMode, hint: String) {
        self.frozen = frozen
        self.nsImage = NSImage(cgImage: frozen.image, size: frozen.screen.frame.size)
        self.windows = windows
        self.mode = mode
        self.hint = hint
        super.init(frame: CGRect(origin: .zero, size: frozen.screen.frame.size))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for area in trackingAreas { removeTrackingArea(area) }
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .activeAlways, .inVisibleRect, .cursorUpdate],
                                       owner: self, userInfo: nil))
    }

    override func cursorUpdate(with event: NSEvent) { NSCursor.crosshair.set() }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .crosshair) }

    // MARK: Events

    override func mouseMoved(with event: NSEvent) {
        mouse = convert(event.locationInWindow, from: nil)
        hovered = mouse.flatMap { p in windows.first { $0.1.contains(p) } }
        NSCursor.crosshair.set()
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        dragStart = p
        selection = nil
        mouse = p
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        guard let start = dragStart else { return }
        let p = convert(event.locationInWindow, from: nil).clamped(to: bounds)
        mouse = p
        if mode == .region {
            selection = CGRect(x: min(start.x, p.x), y: min(start.y, p.y),
                               width: abs(p.x - start.x), height: abs(p.y - start.y))
        }
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        defer { dragStart = nil }
        if let sel = selection, sel.width >= 4, sel.height >= 4 {
            onFinish?(.region(frozen, sel.integral))
            return
        }
        let p = convert(event.locationInWindow, from: nil)
        guard let hit = windows.first(where: { $0.1.contains(p) }) else { selection = nil; needsDisplay = true; return }
        switch mode {
        case .region: onFinish?(.region(frozen, hit.1.integral))
        case .window: onFinish?(.window(hit.0))
        }
    }

    override func rightMouseDown(with event: NSEvent) { onFinish?(.cancelled) }

    override func keyDown(with event: NSEvent) {
        switch Int(event.keyCode) {
        case 53: // Esc
            onFinish?(.cancelled)
        case 49: // Space: switch between area and window
            mode = (mode == .region) ? .window : .region
            selection = nil
            needsDisplay = true
        case 36, 76: // Return
            if let sel = selection, sel.width >= 4 { onFinish?(.region(frozen, sel.integral)) }
            else if let hit = hovered { onFinish?(mode == .window ? .window(hit.0) : .region(frozen, hit.1.integral)) }
        default:
            super.keyDown(with: event)
        }
    }

    // MARK: Drawing

    override func draw(_ dirtyRect: NSRect) {
        nsImage.draw(in: bounds, from: .zero, operation: .copy, fraction: 1, respectFlipped: true, hints: nil)
        NSColor.black.withAlphaComponent(0.38).setFill()
        bounds.fill()

        let highlight: CGRect? = selection ?? (dragStart == nil ? hovered?.1 : nil)
        if let r = highlight, let piece = frozen.crop(r) {
            NSImage(cgImage: piece, size: r.size).draw(in: r, from: .zero, operation: .copy, fraction: 1, respectFlipped: true, hints: nil)
            let path = NSBezierPath(rect: r.insetBy(dx: -0.5, dy: -0.5))
            path.lineWidth = 1.5
            if selection == nil {
                NSColor(srgbRed: 0x4C / 255, green: 0x6B / 255, blue: 0xFF / 255, alpha: 1).setStroke()
                path.lineWidth = 3
            } else {
                NSColor.white.setStroke()
                path.setLineDash([6, 4], count: 2, phase: 0)
            }
            path.stroke()
            drawLabel("\(Int(r.width * frozen.scale)) × \(Int(r.height * frozen.scale))", near: r)
        }

        drawHint()
        if let m = mouse { drawMagnifier(at: m) }
    }

    private func drawLabel(_ text: String, near r: CGRect) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: NSColor.white,
        ]
        let size = (text as NSString).size(withAttributes: attrs)
        var origin = CGPoint(x: r.minX, y: r.maxY + 6)
        if origin.y + size.height + 8 > bounds.maxY { origin.y = r.minY - size.height - 14 }
        if origin.y < 0 { origin.y = r.minY + 6 }
        let box = CGRect(x: origin.x, y: origin.y, width: size.width + 16, height: size.height + 8)
        NSColor(srgbRed: 0x12 / 255, green: 0x17 / 255, blue: 0x26 / 255, alpha: 0.92).setFill()
        NSBezierPath(roundedRect: box, xRadius: box.height / 2, yRadius: box.height / 2).fill()
        (text as NSString).draw(at: CGPoint(x: box.minX + 8, y: box.minY + 4), withAttributes: attrs)
    }

    private func drawHint() {
        let modeText = mode == .region
            ? String(localized: "Drag to select an area · Click a window · Space: window mode · Esc: cancel")
            : String(localized: "Click a window · Space: area mode · Esc: cancel")
        let text = hint.isEmpty ? modeText : "\(hint) — \(modeText)"
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13, weight: .medium),
            .foregroundColor: NSColor.white,
        ]
        let size = (text as NSString).size(withAttributes: attrs)
        let box = CGRect(x: bounds.midX - size.width / 2 - 14, y: 48, width: size.width + 28, height: size.height + 14)
        NSColor(srgbRed: 0x12 / 255, green: 0x17 / 255, blue: 0x26 / 255, alpha: 0.85).setFill()
        NSBezierPath(roundedRect: box, xRadius: box.height / 2, yRadius: box.height / 2).fill()
        (text as NSString).draw(at: CGPoint(x: box.minX + 14, y: box.minY + 7), withAttributes: attrs)
    }

    private func drawMagnifier(at p: CGPoint) {
        let diameter: CGFloat = 112
        let sourcePoints: CGFloat = 14
        var center = CGPoint(x: p.x + 24 + diameter / 2, y: p.y + 24 + diameter / 2)
        if center.x + diameter / 2 > bounds.maxX { center.x = p.x - 24 - diameter / 2 }
        if center.y + diameter / 2 > bounds.maxY { center.y = p.y - 24 - diameter / 2 }
        let circle = CGRect(x: center.x - diameter / 2, y: center.y - diameter / 2, width: diameter, height: diameter)
        let src = CGRect(x: p.x - sourcePoints / 2, y: p.y - sourcePoints / 2, width: sourcePoints, height: sourcePoints)
        guard let piece = frozen.crop(src.intersection(bounds)) else { return }

        NSGraphicsContext.saveGraphicsState()
        let clip = NSBezierPath(ovalIn: circle)
        clip.addClip()
        NSGraphicsContext.current?.imageInterpolation = .none
        NSImage(cgImage: piece, size: src.size).draw(in: circle, from: .zero, operation: .copy, fraction: 1, respectFlipped: true, hints: nil)
        let blue = NSColor(srgbRed: 0x4C / 255, green: 0x6B / 255, blue: 0xFF / 255, alpha: 0.9)
        blue.setFill()
        CGRect(x: circle.midX - 0.75, y: circle.minY, width: 1.5, height: circle.height).fill()
        CGRect(x: circle.minX, y: circle.midY - 0.75, width: circle.width, height: 1.5).fill()
        NSGraphicsContext.restoreGraphicsState()

        let ring = NSBezierPath(ovalIn: circle.insetBy(dx: 1.5, dy: 1.5))
        ring.lineWidth = 3
        NSColor.white.setStroke()
        ring.stroke()

        let coords = "\(Int(p.x * frozen.scale)), \(Int(p.y * frozen.scale))"
        drawLabel(coords, near: CGRect(x: circle.minX, y: circle.minY, width: circle.width, height: circle.height))
    }
}

private extension CGPoint {
    func clamped(to r: CGRect) -> CGPoint {
        CGPoint(x: min(max(x, r.minX), r.maxX), y: min(max(y, r.minY), r.maxY))
    }
}
