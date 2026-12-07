import AppKit
import AVFoundation
import ImageIO
import ScreenCaptureKit
import SwiftUI
import UniformTypeIdentifiers

/// Records an area of a display to an H.264 movie.
final class ScreenRecorder: NSObject, SCStreamOutput, SCStreamDelegate {
    private var stream: SCStream?
    private var writer: AVAssetWriter?
    private var input: AVAssetWriterInput?
    private var started = false
    private let queue = DispatchQueue(label: "app.lrvdlinden.shotkit.recorder")
    let url: URL

    override init() {
        url = FileManager.default.temporaryDirectory.appendingPathComponent(FileStore.fileName(ext: "mp4", prefix: "ShotKit"))
        super.init()
    }

    func start(display: SCDisplay, rect: CGRect, content: SCShareableContent) async throws {
        let filter = SCContentFilter(display: display, excludingApplications: Capturer.ownApplication(in: content), exceptingWindows: [])
        var scale = CGFloat(filter.pointPixelScale)
        // H.264 tops out at 4096 pixels per side.
        scale = min(scale, 4096 / max(rect.width, 1), 4096 / max(rect.height, 1))
        let width = max(2, Int(rect.width * scale) / 2 * 2)
        let height = max(2, Int(rect.height * scale) / 2 * 2)

        let cfg = SCStreamConfiguration()
        cfg.sourceRect = rect
        cfg.width = width
        cfg.height = height
        cfg.minimumFrameInterval = CMTime(value: 1, timescale: 30)
        cfg.showsCursor = true
        cfg.queueDepth = 6
        cfg.pixelFormat = kCVPixelFormatType_32BGRA
        cfg.colorSpaceName = CGColorSpace.sRGB

        let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height,
        ])
        input.expectsMediaDataInRealTime = true
        guard writer.canAdd(input) else { throw CaptureError.failed }
        writer.add(input)
        self.writer = writer
        self.input = input

        let stream = SCStream(filter: filter, configuration: cfg, delegate: self)
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
        try await stream.startCapture()
        self.stream = stream
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen, sampleBuffer.isValid,
              let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]],
              let rawStatus = attachments.first?[.status] as? Int,
              SCFrameStatus(rawValue: rawStatus) == .complete,
              let writer, let input else { return }
        if !started {
            guard writer.startWriting() else { return }
            writer.startSession(atSourceTime: sampleBuffer.presentationTimeStamp)
            started = true
        }
        if input.isReadyForMoreMediaData { input.append(sampleBuffer) }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {}

    /// Stops and returns the finished movie.
    func stop() async throws -> URL {
        try? await stream?.stopCapture()
        stream = nil
        let ok: Bool = await withCheckedContinuation { cont in
            queue.async { [self] in
                guard started, let writer, let input else { cont.resume(returning: false); return }
                input.markAsFinished()
                writer.finishWriting { cont.resume(returning: writer.status == .completed) }
            }
        }
        guard ok else { throw CaptureError.failed }
        return url
    }
}

enum GIFMaker {
    static func makeGIF(from video: URL, to output: URL, fps: Double = 12, maxWidth: CGFloat = 960) async throws {
        let asset = AVURLAsset(url: video)
        let duration = try await asset.load(.duration).seconds
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        generator.maximumSize = CGSize(width: maxWidth, height: maxWidth * 4)

        let count = max(1, Int(duration * fps))
        guard let dest = CGImageDestinationCreateWithURL(output as CFURL, UTType.gif.identifier as CFString, count, nil) else {
            throw CaptureError.failed
        }
        let fileProps = [kCGImagePropertyGIFDictionary as String: [kCGImagePropertyGIFLoopCount as String: 0]]
        CGImageDestinationSetProperties(dest, fileProps as CFDictionary)
        let frameProps = [kCGImagePropertyGIFDictionary as String: [kCGImagePropertyGIFDelayTime as String: 1.0 / fps]]
        for i in 0..<count {
            let time = CMTime(seconds: Double(i) / fps, preferredTimescale: 600)
            let (image, _) = try await generator.image(at: time)
            CGImageDestinationAddImage(dest, image, frameProps as CFDictionary)
        }
        guard CGImageDestinationFinalize(dest) else { throw CaptureError.failed }
    }
}

/// Floating control while a recording runs: elapsed time and Stop.
@MainActor
final class RecordingHUD: ObservableObject {
    @Published var elapsed: TimeInterval = 0
    private var panel: NSPanel?
    private var border: NSWindow?
    private var timer: Task<Void, Never>?
    var onStop: (() -> Void)?

    func show(screen: NSScreen, rect: CGRect, gif: Bool) {
        let f = screen.frame
        let screenRect = CGRect(x: f.minX + rect.minX, y: f.maxY - rect.maxY, width: rect.width, height: rect.height)

        let b = NSWindow(contentRect: screenRect.insetBy(dx: -4, dy: -4), styleMask: [.borderless], backing: .buffered, defer: false)
        b.isOpaque = false
        b.backgroundColor = .clear
        b.ignoresMouseEvents = true
        b.level = .statusBar
        b.hasShadow = false
        b.isReleasedWhenClosed = false
        b.contentView = NSHostingView(rootView: RegionBorder(color: .red))
        b.orderFrontRegardless()
        border = b

        let host = NSHostingView(rootView: RecordingHUDView(hud: self, gif: gif))
        let size = host.fittingSize
        let p = KeyablePanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = false
        p.level = .statusBar
        p.isReleasedWhenClosed = false
        p.contentView = host
        var origin = CGPoint(x: screenRect.midX - size.width / 2, y: screenRect.minY - size.height - 12)
        if origin.y < screen.visibleFrame.minY { origin.y = screenRect.maxY + 12 }
        if origin.y + size.height > screen.visibleFrame.maxY { origin.y = screenRect.minY + 12 }
        p.setFrame(CGRect(origin: origin, size: size), display: true)
        p.orderFrontRegardless()
        panel = p

        let start = Date()
        timer = Task { @MainActor in
            while !Task.isCancelled {
                elapsed = Date().timeIntervalSince(start)
                try? await Task.sleep(for: .milliseconds(250))
            }
        }
    }

    func hide() {
        timer?.cancel()
        panel?.orderOut(nil)
        border?.orderOut(nil)
        panel = nil
        border = nil
    }
}

private struct RecordingHUDView: View {
    @ObservedObject var hud: RecordingHUD
    let gif: Bool

    private var time: String {
        let s = Int(hud.elapsed)
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    var body: some View {
        HStack(spacing: 12) {
            Circle().fill(.red).frame(width: 10, height: 10)
            Text(verbatim: time)
                .font(.callout.monospacedDigit().weight(.semibold))
            Text(verbatim: gif ? "GIF" : "Video")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Button {
                hud.onStop?()
            } label: {
                Label("Stop", systemImage: "stop.fill")
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.primary.opacity(0.08)))
        .padding(10)
        .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
    }
}
