import AppKit
import SwiftUI
import ScreenCaptureKit

/// Joins frames of a scrolling area into one tall image by finding how far the content moved.
final class Stitcher {
    private(set) var width = 0
    private var pixels: [UInt8] = []
    private var lastHashes: [UInt64] = []
    private var lastUniform: [Bool] = []
    private(set) var height = 0
    static let maxHeight = 40_000

    var frameCount = 0

    /// Adds a frame. Returns false when the frame did not fit (other width) or nothing moved.
    @discardableResult
    func add(_ image: CGImage) -> Bool {
        guard let decoded = Self.rgba(image) else { return false }
        let (buf, w, h) = decoded
        let (hashes, uniform) = Self.rowHashes(buf, width: w, height: h)
        if width == 0 {
            width = w; height = h; pixels = buf
            lastHashes = hashes; lastUniform = uniform; frameCount = 1
            return true
        }
        guard w == width, hashes != lastHashes, height < Self.maxHeight else { return false }
        guard let shift = Self.bestShift(last: lastHashes, lastUniform: lastUniform, new: hashes), shift > 0 else {
            return false
        }
        let start = (h - shift) * w * 4
        pixels.append(contentsOf: buf[start...])
        height += shift
        lastHashes = hashes
        lastUniform = uniform
        frameCount += 1
        return true
    }

    func result() -> CGImage? {
        guard width > 0, height > 0 else { return nil }
        let data = Data(pixels) as CFData
        guard let provider = CGDataProvider(data: data) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }

    // MARK: Helpers

    static func rgba(_ image: CGImage) -> ([UInt8], Int, Int)? {
        let w = image.width, h = image.height
        var buf = [UInt8](repeating: 0, count: w * h * 4)
        let ok = buf.withUnsafeMutableBytes { ptr -> Bool in
            guard let ctx = CGContext(data: ptr.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        return ok ? (buf, w, h) : nil
    }

    /// A hash per row (sampling every 3rd pixel) and whether the row is one flat colour.
    static func rowHashes(_ buf: [UInt8], width: Int, height: Int) -> ([UInt64], [Bool]) {
        var hashes = [UInt64](repeating: 0, count: height)
        var uniform = [Bool](repeating: true, count: height)
        buf.withUnsafeBufferPointer { p in
            for y in 0..<height {
                var hash: UInt64 = 0xcbf2_9ce4_8422_2325
                let row = y * width * 4
                let first = (UInt32(p[row]) << 16) | (UInt32(p[row + 1]) << 8) | UInt32(p[row + 2])
                var flat = true
                var x = 0
                while x < width {
                    let i = row + x * 4
                    let v = (UInt32(p[i]) << 16) | (UInt32(p[i + 1]) << 8) | UInt32(p[i + 2])
                    if v != first { flat = false }
                    hash = (hash ^ UInt64(v)) &* 0x100_0000_01b3
                    x += 3
                }
                hashes[y] = hash
                uniform[y] = flat
            }
        }
        return (hashes, uniform)
    }

    /// The scroll distance in rows: new[i] == last[i + shift] for most non-flat rows.
    static func bestShift(last: [UInt64], lastUniform: [Bool], new: [UInt64]) -> Int? {
        let h = min(last.count, new.count)
        guard h > 16 else { return nil }
        var best = 0
        var bestScore = 0.0
        for shift in 1..<(h - h / 8) {
            let overlap = h - shift
            let step = max(1, overlap / 240)
            var matches = 0, total = 0
            var i = 0
            while i < overlap {
                if !lastUniform[i + shift] {
                    total += 1
                    if new[i] == last[i + shift] { matches += 1 }
                }
                i += step
            }
            guard total >= 6 else { continue }
            let score = Double(matches) / Double(total)
            if score > bestScore + 0.0001 {
                bestScore = score
                best = shift
            }
        }
        return bestScore >= 0.6 ? best : nil
    }
}

/// Captures an area again and again while the user scrolls, until they press Done.
@MainActor
final class ScrollingCaptureSession: ObservableObject {
    @Published var frames = 0
    @Published var pixelHeight = 0

    private let frozen: FrozenDisplay
    private let rect: CGRect
    private let stitcher = Stitcher()
    private var loop: Task<Void, Never>?
    private var panel: NSPanel?
    private var border: NSWindow?
    private var continuation: CheckedContinuation<CGImage?, Never>?

    init(frozen: FrozenDisplay, rect: CGRect) {
        self.frozen = frozen
        self.rect = rect
    }

    func run() async -> CGImage? {
        await withCheckedContinuation { cont in
            continuation = cont
            showBorder()
            showPanel()
            loop = Task { @MainActor in
                guard let content = try? await Capturer.shareableContent(),
                      let display = content.displays.first(where: { $0.displayID == frozen.display.displayID }) else {
                    self.finish(cancelled: true)
                    return
                }
                while !Task.isCancelled {
                    if let img = try? await Capturer.capture(display: display, content: content, sourceRect: rect,
                                                             excludeOwnApp: true, showsCursor: false) {
                        stitcher.add(img)
                        frames = stitcher.frameCount
                        pixelHeight = stitcher.height
                    }
                    try? await Task.sleep(for: .milliseconds(180))
                }
            }
        }
    }

    func finish(cancelled: Bool) {
        loop?.cancel()
        loop = nil
        panel?.orderOut(nil)
        border?.orderOut(nil)
        guard let cont = continuation else { return }
        continuation = nil
        cont.resume(returning: cancelled ? nil : stitcher.result())
    }

    private var screenRect: CGRect {
        let f = frozen.screen.frame
        return CGRect(x: f.minX + rect.minX, y: f.maxY - rect.maxY, width: rect.width, height: rect.height)
    }

    private func showBorder() {
        let r = screenRect.insetBy(dx: -4, dy: -4)
        let w = NSWindow(contentRect: r, styleMask: [.borderless], backing: .buffered, defer: false)
        w.isOpaque = false
        w.backgroundColor = .clear
        w.ignoresMouseEvents = true
        w.level = .statusBar
        w.hasShadow = false
        w.isReleasedWhenClosed = false
        w.contentView = NSHostingView(rootView: RegionBorder(color: Theme.logoDot))
        w.orderFrontRegardless()
        border = w
    }

    private func showPanel() {
        let host = NSHostingView(rootView: ScrollingPanelView(session: self))
        let size = host.fittingSize
        let p = KeyablePanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.level = .statusBar
        p.hasShadow = false
        p.isReleasedWhenClosed = false
        p.contentView = host
        let r = screenRect
        var origin = CGPoint(x: r.midX - size.width / 2, y: r.minY - size.height - 12)
        if origin.y < frozen.screen.visibleFrame.minY { origin.y = r.maxY + 12 }
        if origin.y + size.height > frozen.screen.visibleFrame.maxY { origin.y = r.minY + 12 }
        p.setFrame(CGRect(origin: origin, size: size), display: true)
        p.orderFrontRegardless()
        panel = p
    }
}

/// A borderless panel whose buttons can take clicks without activating ShotKit.
final class KeyablePanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

struct RegionBorder: View {
    let color: Color
    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .strokeBorder(color, style: StrokeStyle(lineWidth: 2.5, dash: [8, 5]))
            .padding(1)
    }
}

private struct ScrollingPanelView: View {
    @ObservedObject var session: ScrollingCaptureSession

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "arrow.down.doc")
                .font(.title3)
                .foregroundStyle(Theme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("Scroll slowly down")
                    .font(.callout.weight(.semibold))
                Text(verbatim: "\(session.frames) · \(session.pixelHeight) px")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Button("Cancel") { session.finish(cancelled: true) }
            Button("Done") { session.finish(cancelled: false) }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.primary.opacity(0.08)))
        .padding(10)
        .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
    }
}
