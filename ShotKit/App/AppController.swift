import AppKit
import ScreenCaptureKit
import SwiftUI
import UniformTypeIdentifiers

/// Runs every capture action, from the menu or from a global shortcut.
@MainActor
final class AppController: ObservableObject {
    static let shared = AppController()

    @Published var isRecording = false
    @Published var recent: [URL] = []
    @Published var pinCount = 0
    @Published var hasLastRegion = false

    private let overlay = SelectionOverlay()
    private var busy = false
    private var recorder: ScreenRecorder?
    private var recordingHUD: RecordingHUD?
    private var recordingAsGIF = false
    private var onboardingWindow: NSWindow?

    // MARK: Lifecycle

    func start() {
        Prefs.registerDefaults()
        AppearanceSetting.apply()
        recent = FileStore.history()
        hasLastRegion = Prefs.lastRegion != nil
        HotKeyManager.shared.onAction = { [weak self] action in self?.perform(action) }
        HotKeyManager.shared.install()
        if !UserDefaults.standard.bool(forKey: PrefKey.onboardingDone) || !Capturer.hasPermission {
            showOnboarding()
        }
    }

    func perform(_ action: HotKeyAction) {
        switch action {
        case .region: captureRegion()
        case .lastRegion: captureLastRegion()
        case .window: captureWindow()
        case .fullScreen: captureFullScreen()
        case .scrolling: captureScrolling()
        case .delayed: captureDelayed()
        case .clipboard: openClipboard()
        case .ocr: recognizeText()
        case .record: isRecording ? stopRecording() : startRecording(gif: false)
        }
    }

    func showOnboarding() {
        if let w = onboardingWindow {
            w.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        UserDefaults.standard.set(false, forKey: PrefKey.onboardingDone)
        let w = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 560, height: 460),
                         styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        w.titlebarAppearsTransparent = true
        w.title = String(localized: "Welcome to ShotKit")
        w.isReleasedWhenClosed = false
        w.contentView = NSHostingView(rootView: OnboardingView { [weak self] in self?.finishOnboarding() })
        w.center()
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        onboardingWindow = w
        NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: w, queue: .main) { _ in
            Task { @MainActor in
                UserDefaults.standard.set(true, forKey: PrefKey.onboardingDone)
                AppController.shared.onboardingWindow = nil
            }
        }
    }

    private func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: PrefKey.onboardingDone)
        onboardingWindow?.close()
        onboardingWindow = nil
    }

    // MARK: Permission

    private func ensurePermission() -> Bool {
        if Capturer.hasPermission { return true }
        Capturer.requestPermission()
        showOnboarding()
        return false
    }

    private func report(_ error: Error) {
        if let e = error as? SCStreamError, e.code == .userDeclined {
            Toast.shared.show(CaptureError.noPermission.localizedDescription, symbol: "lock.shield")
            showOnboarding()
        } else {
            Toast.shared.show(error.localizedDescription, symbol: "exclamationmark.triangle.fill", seconds: 3)
        }
    }

    // MARK: Selection

    /// Freezes the screens and lets the user pick an area or a window.
    private func select(mode: SelectionMode, hint: String = "") async throws -> SelectionResult {
        let content = try await Capturer.shareableContent()
        let frozen = try await Capturer.freezeAll(content: content)
        return await overlay.run(frozen: frozen, windows: Capturer.orderedWindows(content), mode: mode, hint: hint)
    }

    private func run(_ work: @escaping @MainActor () async throws -> Void) {
        guard !busy, ensurePermission() else { return }
        busy = true
        Task { @MainActor in
            defer { busy = false }
            do { try await work() } catch { report(error) }
        }
    }

    // MARK: Screenshots

    func captureRegion() {
        run { [self] in
            switch try await select(mode: .region) {
            case .region(let frozen, let rect):
                remember(frozen: frozen, rect: rect)
                guard let image = frozen.crop(rect) else { throw CaptureError.failed }
                deliver(Capture(image: image, scale: frozen.scale))
            case .window(let window):
                deliver(try await Capturer.capture(window: window))
            case .cancelled:
                break
            }
        }
    }

    func captureWindow() {
        run { [self] in
            switch try await select(mode: .window) {
            case .window(let window):
                try await Task.sleep(for: .milliseconds(120))
                deliver(try await Capturer.capture(window: window))
            case .region(let frozen, let rect):
                guard let image = frozen.crop(rect) else { throw CaptureError.failed }
                deliver(Capture(image: image, scale: frozen.scale))
            case .cancelled:
                break
            }
        }
    }

    func captureFullScreen() {
        run { [self] in
            let content = try await Capturer.shareableContent()
            guard let screen = Capturer.screenUnderMouse, let id = Capturer.displayID(of: screen),
                  let display = content.displays.first(where: { $0.displayID == id }) ?? content.displays.first else {
                throw CaptureError.noDisplay
            }
            let image = try await Capturer.capture(display: display, content: content)
            deliver(Capture(image: image, scale: CGFloat(image.width) / CGFloat(display.width)))
        }
    }

    func captureLastRegion() {
        guard let last = Prefs.lastRegion else { captureRegion(); return }
        run { [self] in
            let content = try await Capturer.shareableContent()
            guard let display = content.displays.first(where: { $0.displayID == last.display }) else {
                throw CaptureError.noDisplay
            }
            let image = try await Capturer.capture(display: display, content: content, sourceRect: last.rect)
            deliver(Capture(image: image, scale: CGFloat(image.width) / max(last.rect.width, 1)))
        }
    }

    func captureDelayed() {
        run { [self] in
            for s in stride(from: Prefs.delaySeconds, to: 0, by: -1) {
                Toast.shared.show(String(localized: "Screenshot in") + " \(s) s", symbol: "timer", seconds: 1.2)
                try await Task.sleep(for: .seconds(1))
            }
            Toast.shared.hide()
            switch try await select(mode: .region) {
            case .region(let frozen, let rect):
                remember(frozen: frozen, rect: rect)
                guard let image = frozen.crop(rect) else { throw CaptureError.failed }
                deliver(Capture(image: image, scale: frozen.scale))
            case .window(let window):
                deliver(try await Capturer.capture(window: window))
            case .cancelled:
                break
            }
        }
    }

    func captureScrolling() {
        run { [self] in
            guard case .region(let frozen, let rect) = try await select(mode: .region, hint: String(localized: "Select the area that scrolls")) else { return }
            let session = ScrollingCaptureSession(frozen: frozen, rect: rect)
            Toast.shared.show(String(localized: "Scroll slowly down, then press Done"), symbol: "arrow.down.doc", seconds: 3)
            guard let image = await session.run() else { return }
            deliver(Capture(image: image, scale: frozen.scale))
        }
    }

    // MARK: Text and pins

    func recognizeText() {
        run { [self] in
            guard case .region(let frozen, let rect) = try await select(mode: .region, hint: String(localized: "Select the text to copy")),
                  let image = frozen.crop(rect) else { return }
            remember(frozen: frozen, rect: rect)
            let text = await TextRecognizer.recognize(image)
            if text.isEmpty {
                Toast.shared.show(String(localized: "No text found"), symbol: "text.magnifyingglass")
            } else {
                FileStore.copy(text: text)
                Toast.shared.show(String(localized: "Text copied to clipboard"), symbol: "text.viewfinder")
            }
        }
    }

    func pinRegion() {
        run { [self] in
            guard case .region(let frozen, let rect) = try await select(mode: .region, hint: String(localized: "Select the area to pin")),
                  let image = frozen.crop(rect) else { return }
            Capturer.playShutter()
            let f = frozen.screen.frame
            PinController.pin(Capture(image: image, scale: frozen.scale),
                              screenRect: CGRect(x: f.minX + rect.minX, y: f.maxY - rect.maxY, width: rect.width, height: rect.height))
        }
    }

    // MARK: Recording

    func startRecording(gif: Bool) {
        guard !isRecording else { return }
        run { [self] in
            guard case .region(let frozen, let rect) = try await select(mode: .region, hint: String(localized: "Select the area to record")) else { return }
            let content = try await Capturer.shareableContent()
            guard let display = content.displays.first(where: { $0.displayID == frozen.display.displayID }) else { throw CaptureError.noDisplay }
            let recorder = ScreenRecorder()
            try await recorder.start(display: display, rect: rect, content: content)
            self.recorder = recorder
            recordingAsGIF = gif
            isRecording = true
            let hud = RecordingHUD()
            hud.onStop = { [weak self] in self?.stopRecording() }
            hud.show(screen: frozen.screen, rect: rect, gif: gif)
            recordingHUD = hud
        }
    }

    func stopRecording() {
        guard isRecording, let recorder else { return }
        isRecording = false
        recordingHUD?.hide()
        recordingHUD = nil
        self.recorder = nil
        let gif = recordingAsGIF
        Task { @MainActor in
            do {
                let movie = try await recorder.stop()
                let folder = FileStore.moviesFolder
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                let target: URL
                if gif {
                    Toast.shared.show(String(localized: "Making GIF…"), symbol: "hourglass", seconds: 30)
                    target = folder.appendingPathComponent(FileStore.fileName(ext: "gif"))
                    try await GIFMaker.makeGIF(from: movie, to: target)
                    try? FileManager.default.removeItem(at: movie)
                } else {
                    target = folder.appendingPathComponent(movie.lastPathComponent)
                    try FileManager.default.moveItem(at: movie, to: target)
                }
                Toast.shared.show(String(localized: "Recording saved"), symbol: "film")
                NSWorkspace.shared.activateFileViewerSelecting([target])
            } catch {
                report(error)
            }
        }
    }

    // MARK: Opening images

    func openClipboard() {
        guard let image = FileStore.imageFromPasteboard() else {
            Toast.shared.show(String(localized: "There is no image on the clipboard"), symbol: "doc.on.clipboard")
            return
        }
        EditorWindowController.open(Capture(image: image, scale: NSScreen.main?.backingScaleFactor ?? 2))
    }

    func openFile() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url, let image = FileStore.image(at: url) else { return }
        EditorWindowController.open(Capture(image: image, scale: 1))
    }

    func openRecent(_ url: URL) {
        guard let image = FileStore.image(at: url) else { return }
        EditorWindowController.open(Capture(image: image, scale: NSScreen.main?.backingScaleFactor ?? 2))
    }

    func clearHistory() {
        FileStore.clearHistory()
        recent = []
        Toast.shared.show(String(localized: "Recent captures cleared"))
    }

    // MARK: Delivery

    private func remember(frozen: FrozenDisplay, rect: CGRect) {
        Prefs.lastRegion = (frozen.display.displayID, rect)
        hasLastRegion = true
    }

    /// Sound, history, then the actions chosen under "After capturing".
    private func deliver(_ capture: Capture) {
        Capturer.playShutter()
        FileStore.addToHistory(capture.image)
        recent = FileStore.history()

        var anything = false
        if Prefs.copyAfter {
            FileStore.copy(capture.image)
            anything = true
        }
        if Prefs.saveAfter {
            do {
                let url = try FileStore.save(capture.image)
                Toast.shared.show(String(localized: "Saved as") + " " + url.lastPathComponent)
            } catch {
                report(error)
            }
            anything = true
        } else if Prefs.copyAfter && !Prefs.openEditor {
            Toast.shared.show(String(localized: "Copied to clipboard"))
        }
        if Prefs.openEditor || !anything {
            EditorWindowController.open(capture)
        }
    }
}
