import AppKit
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class EditorModel: ObservableObject {
    @Published private(set) var image: CGImage
    @Published var annotations: [Annotation] = []
    @Published var tool: Tool = .arrow { didSet { if tool != .select { selectedID = nil }; if tool != .crop { cropRect = nil } } }
    @Published var color: NSColor = .systemRed { didSet { updateSelected { $0.color = color } } }
    /// Line width in points; multiplied by `scale` for image pixels.
    @Published var lineWidth: CGFloat = 4 { didSet { updateSelected { $0.lineWidth = lineWidth * scale } } }
    @Published var selectedID: UUID?
    @Published var draft: Annotation?
    @Published var cropRect: CGRect?
    @Published var editingTextID: UUID?
    @Published var editingText = ""

    /// Pixels per point of the capture (2 on Retina).
    let scale: CGFloat
    private(set) var pixelated: CGImage?
    private var undoStack: [(CGImage, [Annotation])] = []
    private var redoStack: [(CGImage, [Annotation])] = []

    init(capture: Capture) {
        image = capture.image
        scale = max(1, capture.scale)
        pixelated = AnnotationRenderer.pixelate(capture.image)
    }

    var pixelSize: CGSize { CGSize(width: image.width, height: image.height) }
    var pointSize: CGSize { CGSize(width: CGFloat(image.width) / scale, height: CGFloat(image.height) / scale) }
    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }
    var nextCounter: Int { (annotations.filter { $0.kind == .counter }.map(\.number).max() ?? 0) + 1 }

    // MARK: Undo

    private func pushUndo() {
        undoStack.append((image, annotations))
        if undoStack.count > 100 { undoStack.removeFirst() }
        redoStack.removeAll()
    }

    func undo() {
        commitText()
        guard let last = undoStack.popLast() else { return }
        redoStack.append((image, annotations))
        restore(last)
    }

    func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append((image, annotations))
        restore(next)
    }

    private func restore(_ state: (CGImage, [Annotation])) {
        if state.0 !== image {
            image = state.0
            pixelated = AnnotationRenderer.pixelate(image)
        }
        annotations = state.1
        selectedID = nil
    }

    // MARK: Drawing gestures (points in image pixels)

    private var moveAnchor: CGPoint?
    private var movedOnce = false

    func began(at p: CGPoint) {
        commitText()
        switch tool {
        case .select:
            let hit = annotations.last { $0.hitTest(p, tolerance: 6 * scale) }
            selectedID = hit?.id
            moveAnchor = hit == nil ? nil : p
            movedOnce = false
            if let hit {
                color = hit.color
                lineWidth = hit.lineWidth / scale
            }
        case .crop:
            draft = Annotation(kind: .crop, start: p, end: p, color: .white, lineWidth: 1)
        case .counter:
            draft = Annotation(kind: .counter, start: p, end: p, color: color, lineWidth: lineWidth * scale, number: nextCounter)
        case .highlight:
            draft = Annotation(kind: .highlight, start: p, end: p, color: color == .systemRed ? .systemYellow : color, lineWidth: lineWidth * scale)
        default:
            draft = Annotation(kind: tool, start: p, end: p, color: color, lineWidth: lineWidth * scale)
        }
    }

    func changed(to p: CGPoint, constrain: Bool) {
        if tool == .select {
            guard let anchor = moveAnchor, let id = selectedID, let i = annotations.firstIndex(where: { $0.id == id }) else { return }
            if !movedOnce { pushUndo(); movedOnce = true }
            annotations[i] = annotations[i].moved(by: CGSize(width: p.x - anchor.x, height: p.y - anchor.y))
            moveAnchor = p
            return
        }
        guard var d = draft else { return }
        if d.kind == .counter {
            d.start = p; d.end = p
        } else if constrain {
            let dx = p.x - d.start.x, dy = p.y - d.start.y
            if d.kind == .line || d.kind == .arrow {
                // Snap to 45°.
                let angle = (atan2(dy, dx) / (.pi / 4)).rounded() * (.pi / 4)
                let len = hypot(dx, dy)
                d.end = CGPoint(x: d.start.x + len * cos(angle), y: d.start.y + len * sin(angle))
            } else {
                let s = max(abs(dx), abs(dy))
                d.end = CGPoint(x: d.start.x + (dx < 0 ? -s : s), y: d.start.y + (dy < 0 ? -s : s))
            }
        } else {
            d.end = p
        }
        draft = d
    }

    func ended(at p: CGPoint) {
        moveAnchor = nil
        guard let d = draft else { return }
        draft = nil
        switch d.kind {
        case .crop:
            let r = d.rect.intersection(CGRect(origin: .zero, size: pixelSize))
            cropRect = (r.isNull || r.width < 4 || r.height < 4) ? nil : r
        case .counter:
            pushUndo()
            annotations.append(d)
        case .text:
            var t = d
            t.end = t.start
            pushUndo()
            annotations.append(t)
            selectedID = t.id
            editingTextID = t.id
            editingText = ""
        default:
            let minSize = 3 * scale
            guard hypot(d.end.x - d.start.x, d.end.y - d.start.y) >= minSize else { return }
            pushUndo()
            annotations.append(d)
        }
    }

    // MARK: Editing

    func commitText() {
        guard let id = editingTextID else { return }
        editingTextID = nil
        guard let i = annotations.firstIndex(where: { $0.id == id }) else { return }
        let text = editingText.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty {
            annotations.remove(at: i)
            selectedID = nil
        } else {
            annotations[i].text = text
        }
        editingText = ""
    }

    func editText(of id: UUID) {
        guard let a = annotations.first(where: { $0.id == id }), a.kind == .text else { return }
        pushUndo()
        editingText = a.text
        editingTextID = id
    }

    private func updateSelected(_ change: (inout Annotation) -> Void) {
        guard let id = selectedID, let i = annotations.firstIndex(where: { $0.id == id }) else { return }
        var a = annotations[i]
        change(&a)
        if a != annotations[i] {
            pushUndo()
            annotations[i] = a
        }
    }

    func deleteSelected() {
        guard let id = selectedID else { return }
        pushUndo()
        annotations.removeAll { $0.id == id }
        selectedID = nil
    }

    func applyCrop() {
        guard let r = cropRect?.integral, let cropped = image.cropping(to: r) else { return }
        pushUndo()
        image = cropped
        pixelated = AnnotationRenderer.pixelate(cropped)
        annotations = annotations.map { $0.moved(by: CGSize(width: -r.minX, height: -r.minY)) }
        cropRect = nil
        tool = .select
    }

    // MARK: Output

    func render() -> CGImage {
        commitText()
        return AnnotationRenderer.render(image: image, annotations: annotations, pixelated: pixelated) ?? image
    }

    var capture: Capture { Capture(image: render(), scale: scale) }
}
