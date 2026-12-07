import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct EditorView: View {
    @ObservedObject var model: EditorModel
    @AppStorage(PrefKey.onboardingDone) private var onboardingDone = false
    @State private var dragging = false
    @FocusState private var textFocused: Bool

    private let swatches: [(NSColor, String)] = [
        (.systemRed, String(localized: "Red")),
        (.systemOrange, String(localized: "Orange")),
        (.systemYellow, String(localized: "Yellow")),
        (.systemGreen, String(localized: "Green")),
        (NSColor(srgbRed: 0x27 / 255, green: 0x47 / 255, blue: 0xE8 / 255, alpha: 1), String(localized: "Blue")),
        (.black, String(localized: "Black")),
        (.white, String(localized: "White")),
    ]

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()
            canvasArea
            Divider()
            bottomBar
        }
        .frame(minWidth: 820, minHeight: 480)
        .reviewPrompt(isCalm: onboardingDone)
    }

    // MARK: Toolbar

    private var toolbar: some View {
        HStack(spacing: 2) {
            ForEach(Tool.allCases) { t in
                Button {
                    model.tool = t
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: t.symbol).font(.system(size: 15))
                        Text(verbatim: t.title).font(.caption2)
                    }
                    .frame(minWidth: 52)
                    .padding(.vertical, 5)
                    .foregroundStyle(model.tool == t ? Theme.accent : .primary)
                    .background(model.tool == t ? Theme.accent.opacity(0.14) : .clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(t.title)
                .accessibilityLabel(Text(verbatim: t.title))
            }

            Divider().frame(height: 34).padding(.horizontal, 6)

            HStack(spacing: 6) {
                ForEach(swatches.indices, id: \.self) { i in
                    let c = swatches[i].0
                    let name = swatches[i].1
                    Button { model.color = c } label: {
                        Circle()
                            .fill(Color(nsColor: c))
                            .frame(width: 18, height: 18)
                            .overlay(Circle().strokeBorder(Color.primary.opacity(0.2)))
                            .padding(2)
                            .overlay(Circle().strokeBorder(Theme.accent, lineWidth: model.color == c ? 2 : 0))
                    }
                    .buttonStyle(.plain)
                    .help(name)
                    .accessibilityLabel(Text(verbatim: name))
                }
                ColorPicker("Colour", selection: Binding(
                    get: { Color(nsColor: model.color) },
                    set: { model.color = NSColor($0) }
                ))
                .labelsHidden()
            }

            Picker("Thickness", selection: $model.lineWidth) {
                ForEach([2, 4, 6, 8, 12] as [CGFloat], id: \.self) { w in
                    Text(verbatim: "\(Int(w)) pt").tag(w)
                }
            }
            .frame(width: 150)
            .padding(.leading, 8)

            Spacer(minLength: 8)

            if model.tool == .crop, model.cropRect != nil {
                Button("Cancel") { model.cropRect = nil }
                Button("Apply crop") { model.applyCrop() }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
            }

            if let id = model.selectedID, model.annotations.first(where: { $0.id == id })?.kind == .text, model.editingTextID == nil {
                Button("Edit text") { model.editText(of: id) }
            }

            Button { model.undo() } label: { Image(systemName: "arrow.uturn.backward") }
                .keyboardShortcut("z")
                .disabled(!model.canUndo)
                .help(String(localized: "Undo"))
                .accessibilityLabel(Text("Undo"))
            Button { model.redo() } label: { Image(systemName: "arrow.uturn.forward") }
                .keyboardShortcut("z", modifiers: [.command, .shift])
                .disabled(!model.canRedo)
                .help(String(localized: "Redo"))
                .accessibilityLabel(Text("Redo"))
            Button { model.deleteSelected() } label: { Image(systemName: "trash") }
                .keyboardShortcut(model.editingTextID == nil ? KeyboardShortcut(.delete, modifiers: []) : nil)
                .disabled(model.selectedID == nil || model.editingTextID != nil)
                .help(String(localized: "Delete"))
                .accessibilityLabel(Text("Delete"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: Canvas

    private var canvasArea: some View {
        GeometryReader { geo in
            let avail = CGSize(width: max(100, geo.size.width - 48), height: max(100, geo.size.height - 48))
            let fit = min(1, avail.width / model.pointSize.width, avail.height / model.pointSize.height)
            let display = CGSize(width: model.pointSize.width * fit, height: model.pointSize.height * fit)
            let k = display.width / model.pixelSize.width

            ZStack(alignment: .topLeading) {
                Canvas { ctx, _ in
                    ctx.scaleBy(x: k, y: k)
                    ctx.draw(Image(decorative: model.image, scale: 1), in: CGRect(origin: .zero, size: model.pixelSize))
                    var shown = model.annotations.filter { $0.id != model.editingTextID }
                    if let d = model.draft, d.kind != .crop { shown.append(d) }
                    let pixelated = model.pixelated
                    let size = model.pixelSize
                    ctx.withCGContext { cg in
                        AnnotationRenderer.draw(shown, in: cg, pixelated: pixelated, imageSize: size)
                    }
                    if let id = model.selectedID, model.tool == .select,
                       let a = model.annotations.first(where: { $0.id == id }) {
                        ctx.stroke(Path(a.bounds.insetBy(dx: -4 / k, dy: -4 / k)), with: .color(Theme.logoDot),
                                   style: StrokeStyle(lineWidth: 1.5 / k, dash: [6 / k, 4 / k]))
                    }
                    if let crop = model.cropRect ?? (model.draft?.kind == .crop ? model.draft?.rect : nil) {
                        var outside = Path(CGRect(origin: .zero, size: size))
                        outside.addRect(crop)
                        ctx.fill(outside, with: .color(.black.opacity(0.45)), style: FillStyle(eoFill: true))
                        ctx.stroke(Path(crop), with: .color(.white), style: StrokeStyle(lineWidth: 1.5 / k, dash: [6 / k, 4 / k]))
                    }
                }
                .frame(width: display.width, height: display.height)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .local)
                        .onChanged { v in
                            if !dragging {
                                dragging = true
                                model.began(at: CGPoint(x: v.startLocation.x / k, y: v.startLocation.y / k))
                            }
                            model.changed(to: CGPoint(x: v.location.x / k, y: v.location.y / k),
                                          constrain: NSEvent.modifierFlags.contains(.shift))
                        }
                        .onEnded { v in
                            dragging = false
                            model.ended(at: CGPoint(x: v.location.x / k, y: v.location.y / k))
                        }
                )
                .onContinuousHover { phase in
                    if case .active = phase {
                        (model.tool == .select ? NSCursor.arrow : (model.tool == .text ? NSCursor.iBeam : NSCursor.crosshair)).set()
                    } else {
                        NSCursor.arrow.set()
                    }
                }

                if let id = model.editingTextID, let a = model.annotations.first(where: { $0.id == id }) {
                    TextField("Type text", text: $model.editingText, axis: .vertical)
                        .textFieldStyle(.plain)
                        .font(.system(size: max(11, a.fontSize * k), weight: .semibold))
                        .foregroundStyle(Color(nsColor: a.color))
                        .frame(minWidth: 180, maxWidth: max(180, display.width - a.start.x * k - 8), alignment: .leading)
                        .padding(4)
                        .background(Color(nsColor: .textBackgroundColor).opacity(0.85), in: RoundedRectangle(cornerRadius: 4))
                        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Theme.accent))
                        .offset(x: a.start.x * k, y: a.start.y * k)
                        .focused($textFocused)
                        .onSubmit { model.commitText() }
                        .onAppear { textFocused = true }
                        .onExitCommand { model.commitText() }
                }
            }
            .frame(width: display.width, height: display.height)
            .clipShape(Rectangle())
            .shadow(color: .black.opacity(0.18), radius: 10, y: 3)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(nsColor: .underPageBackgroundColor))
    }

    // MARK: Destinations

    private var bottomBar: some View {
        HStack(spacing: 8) {
            Button { EditorActions.copy(model) } label: { Label("Copy", systemImage: "doc.on.doc") }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(model.editingTextID == nil ? KeyboardShortcut("c") : nil)
            Button { EditorActions.save(model) } label: { Label("Save", systemImage: "square.and.arrow.down") }
                .keyboardShortcut("s")
            Button { EditorActions.saveAs(model) } label: { Label("Save as…", systemImage: "folder") }
                .keyboardShortcut("s", modifiers: [.command, .shift])
            ShareLink(item: RenderedImage { model.render() },
                      preview: SharePreview(Text(verbatim: "ShotKit"), image: Image(nsImage: NSApp.applicationIconImage))) {
                Label("Share", systemImage: "square.and.arrow.up")
            }
            Button { EditorActions.print(model) } label: { Label("Print", systemImage: "printer") }
                .keyboardShortcut("p")
            Button { EditorActions.pin(model) } label: { Label("Pin", systemImage: "pin") }
            Button { EditorActions.recognizeText(model) } label: { Label("Copy text", systemImage: "text.viewfinder") }
            Button { EditorActions.openInPreview(model) } label: { Label("Open in Preview", systemImage: "eye") }
            Spacer()
            Text(verbatim: "\(model.image.width) × \(model.image.height)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .labelStyle(.titleAndIcon)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}

/// Renders the edited image only when the share sheet asks for it.
struct RenderedImage: Transferable {
    let make: @MainActor () -> CGImage

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { item in
            let image = await item.make()
            guard let data = FileStore.data(for: image, format: .png) else { throw CocoaError(.fileWriteUnknown) }
            return data
        }
    }
}

@MainActor
enum EditorActions {
    static func copy(_ model: EditorModel) {
        FileStore.copy(model.render())
        Toast.shared.show(String(localized: "Copied to clipboard"))
    }

    static func save(_ model: EditorModel) {
        do {
            let url = try FileStore.save(model.render())
            Toast.shared.show(String(localized: "Saved as") + " " + url.lastPathComponent)
        } catch {
            Toast.shared.show(error.localizedDescription, symbol: "exclamationmark.triangle.fill")
        }
    }

    static func saveAs(_ model: EditorModel) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png, .jpeg]
        panel.nameFieldStringValue = FileStore.fileName(ext: Prefs.fileFormat.ext)
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let format: FileFormat = ["jpg", "jpeg"].contains(url.pathExtension.lowercased()) ? .jpg : .png
        guard let data = FileStore.data(for: model.render(), format: format) else { return }
        do {
            try data.write(to: url, options: .atomic)
            Toast.shared.show(String(localized: "Saved as") + " " + url.lastPathComponent)
        } catch {
            Toast.shared.show(error.localizedDescription, symbol: "exclamationmark.triangle.fill")
        }
    }

    static func print(_ model: EditorModel) {
        let size = model.pointSize
        let view = NSImageView(frame: CGRect(origin: .zero, size: size))
        view.image = NSImage(cgImage: model.render(), size: size)
        view.imageScaling = .scaleProportionallyUpOrDown
        let info = (NSPrintInfo.shared.copy() as? NSPrintInfo) ?? NSPrintInfo()
        info.horizontalPagination = .fit
        info.verticalPagination = .fit
        info.isHorizontallyCentered = true
        info.isVerticallyCentered = true
        info.orientation = size.width > size.height ? .landscape : .portrait
        NSPrintOperation(view: view, printInfo: info).run()
    }

    static func pin(_ model: EditorModel) {
        PinController.pin(model.capture)
    }

    static func recognizeText(_ model: EditorModel) {
        let image = model.render()
        Task { @MainActor in
            let text = await TextRecognizer.recognize(image)
            if text.isEmpty {
                Toast.shared.show(String(localized: "No text found"), symbol: "text.magnifyingglass")
            } else {
                FileStore.copy(text: text)
                Toast.shared.show(String(localized: "Text copied to clipboard"), symbol: "text.viewfinder")
            }
        }
    }

    static func openInPreview(_ model: EditorModel) {
        guard let url = FileStore.temporaryFile(for: model.render()) else { return }
        let preview = URL(fileURLWithPath: "/System/Applications/Preview.app")
        NSWorkspace.shared.open([url], withApplicationAt: preview, configuration: NSWorkspace.OpenConfiguration(), completionHandler: nil)
    }
}

/// One editor window per capture.
@MainActor
final class EditorWindowController: NSObject, NSWindowDelegate {
    private static var controllers: [EditorWindowController] = []

    let window: NSWindow
    let model: EditorModel

    static func open(_ capture: Capture) {
        let controller = EditorWindowController(capture: capture)
        controllers.append(controller)
        controller.window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private init(capture: Capture) {
        model = EditorModel(capture: capture)
        let vf = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
        let chrome = CGSize(width: 48, height: 48 + 64 + 52)
        let width = min(max(model.pointSize.width + chrome.width, 820), vf.width * 0.9)
        let height = min(max(model.pointSize.height + chrome.height, 480), vf.height * 0.9)
        window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: width, height: height),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable],
                          backing: .buffered, defer: false)
        super.init()
        window.title = "ShotKit — " + FileStore.fileName(ext: "png").replacingOccurrences(of: ".png", with: "")
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: EditorView(model: model))
        window.delegate = self
        window.center()
        window.setFrameAutosaveName("")
    }

    func windowWillClose(_ notification: Notification) {
        Self.controllers.removeAll { $0 === self }
    }
}
