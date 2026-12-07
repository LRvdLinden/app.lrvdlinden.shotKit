import AppKit
import SwiftUI

enum Tool: String, CaseIterable, Identifiable {
    case select, rectangle, ellipse, arrow, line, text, highlight, blur, counter, crop

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .select: "cursorarrow"
        case .rectangle: "rectangle"
        case .ellipse: "circle"
        case .arrow: "arrow.up.right"
        case .line: "line.diagonal"
        case .text: "textformat"
        case .highlight: "highlighter"
        case .blur: "eye.slash"
        case .counter: "1.circle"
        case .crop: "crop"
        }
    }

    var title: String {
        switch self {
        case .select: String(localized: "Select")
        case .rectangle: String(localized: "Rectangle")
        case .ellipse: String(localized: "Ellipse")
        case .arrow: String(localized: "Arrow")
        case .line: String(localized: "Line")
        case .text: String(localized: "Text")
        case .highlight: String(localized: "Highlight")
        case .blur: String(localized: "Blur")
        case .counter: String(localized: "Counter")
        case .crop: String(localized: "Crop")
        }
    }

    /// Tools that leave an annotation behind.
    var draws: Bool { self != .select && self != .crop }
}

struct Annotation: Identifiable, Equatable {
    let id: UUID
    var kind: Tool
    /// Image pixels, top-left origin.
    var start: CGPoint
    var end: CGPoint
    var color: NSColor
    /// Pixels in the image.
    var lineWidth: CGFloat
    var text: String = ""
    var number: Int = 0

    init(kind: Tool, start: CGPoint, end: CGPoint, color: NSColor, lineWidth: CGFloat, text: String = "", number: Int = 0) {
        self.id = UUID()
        self.kind = kind
        self.start = start
        self.end = end
        self.color = color
        self.lineWidth = lineWidth
        self.text = text
        self.number = number
    }

    var rect: CGRect {
        CGRect(x: min(start.x, end.x), y: min(start.y, end.y), width: abs(end.x - start.x), height: abs(end.y - start.y))
    }

    var fontSize: CGFloat { max(12, lineWidth * 5) }
    var counterRadius: CGFloat { max(11, lineWidth * 3.5) }

    /// Area used for hit-testing and the selection outline.
    var bounds: CGRect {
        switch kind {
        case .counter:
            let r = counterRadius
            return CGRect(x: start.x - r, y: start.y - r, width: r * 2, height: r * 2)
        case .text:
            let size = AnnotationRenderer.textSize(self)
            return CGRect(origin: start, size: size)
        default:
            return rect.insetBy(dx: -lineWidth, dy: -lineWidth)
        }
    }

    func hitTest(_ p: CGPoint, tolerance: CGFloat) -> Bool {
        switch kind {
        case .line, .arrow:
            return distance(from: p, toSegment: start, end) <= tolerance + lineWidth
        case .rectangle, .ellipse:
            let outer = rect.insetBy(dx: -tolerance, dy: -tolerance)
            let inner = rect.insetBy(dx: tolerance + lineWidth, dy: tolerance + lineWidth)
            return outer.contains(p) && (inner.isNull || !inner.contains(p) || rect.width < 30 || rect.height < 30)
        default:
            return bounds.insetBy(dx: -tolerance, dy: -tolerance).contains(p)
        }
    }

    func moved(by d: CGSize) -> Annotation {
        var a = self
        a.start = CGPoint(x: start.x + d.width, y: start.y + d.height)
        a.end = CGPoint(x: end.x + d.width, y: end.y + d.height)
        return a
    }

    static func == (lhs: Annotation, rhs: Annotation) -> Bool {
        lhs.id == rhs.id && lhs.start == rhs.start && lhs.end == rhs.end && lhs.text == rhs.text
            && lhs.color == rhs.color && lhs.lineWidth == rhs.lineWidth && lhs.number == rhs.number && lhs.kind == rhs.kind
    }
}

private func distance(from p: CGPoint, toSegment a: CGPoint, _ b: CGPoint) -> CGFloat {
    let dx = b.x - a.x, dy = b.y - a.y
    let len2 = dx * dx + dy * dy
    guard len2 > 0 else { return hypot(p.x - a.x, p.y - a.y) }
    let t = max(0, min(1, ((p.x - a.x) * dx + (p.y - a.y) * dy) / len2))
    return hypot(p.x - (a.x + t * dx), p.y - (a.y + t * dy))
}
